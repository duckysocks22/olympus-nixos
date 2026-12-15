#!/usr/bin/env python3
import asyncio
import json
import os
import re
import signal
import struct
import time

def need_env(name):
    value = os.environ.get(name)
    if not value:
        raise SystemExit(f"mc-idle: missing required environment variable {name}")
    return value


SERVER_DIR = os.path.realpath(need_env("MC_SERVER_DIR"))
PROPS_FILE = os.environ.get("MC_PROPS_FILE") or os.path.join(SERVER_DIR, "server.properties")
PID_FILE = need_env("MC_PID_FILE")

LISTEN_HOST = os.environ.get("MC_LISTEN_HOST", "0.0.0.0")
LISTEN_PORT = int(need_env("MC_LISTEN_PORT"))
BACKEND_HOST = os.environ.get("MC_BACKEND_HOST", "127.0.0.1")
BACKEND_PORT = int(need_env("MC_BACKEND_PORT"))

IDLE_SECONDS = float(os.environ.get("MC_IDLE_SECONDS", "60"))
POLL_SECONDS = float(os.environ.get("MC_POLL_SECONDS", "10"))
RCON_HOST = os.environ.get("MC_RCON_HOST", "127.0.0.1")
SERVER_NAME = os.environ.get("MC_NAME", "Minecraft")
VERSION_NAME = os.environ.get("MC_VERSION_NAME", SERVER_NAME)
SLEEPING_MOTD = os.environ.get(
    "MC_MOTD", f"§b{SERVER_NAME}§r\n§7💤 Sleeping — join to wake"
)

PLAYER_RE = re.compile(r"There are (\d+) of a max")


def log(msg):
    print(f"[mc-idle:{SERVER_NAME}] {msg}", flush=True)


def read_props():
    props = {}
    with open(PROPS_FILE, encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            props[k.strip()] = v.strip()
    return props


def read_pid():
    try:
        with open(PID_FILE, encoding="ascii") as f:
            pid = int(f.read().strip())
    except (OSError, ValueError):
        return None
    if pid <= 1 or pid == os.getpid():
        return None
    try:
        exe = os.readlink(f"/proc/{pid}/exe")
        cwd = os.readlink(f"/proc/{pid}/cwd")
    except OSError:
        return None
    if "java" not in os.path.basename(exe) or os.path.realpath(cwd) != SERVER_DIR:
        return None
    return pid


def max_players():
    try:
        return max(1, int(read_props().get("max-players", "20")))
    except (OSError, ValueError):
        return 20


def send_signal(sig):
    pid = read_pid()
    if pid is None:
        return False
    try:
        os.kill(pid, sig)
        return True
    except OSError:
        return False


def enc_varint(n):
    n &= 0xFFFFFFFF
    out = bytearray()
    while True:
        b = n & 0x7F
        n >>= 7
        if n:
            out.append(b | 0x80)
        else:
            out.append(b)
            return bytes(out)


async def read_varint_async(reader):
    val = 0
    shift = 0
    raw = bytearray()
    for _ in range(5):
        b = await reader.readexactly(1)
        raw += b
        byte = b[0]
        val |= (byte & 0x7F) << shift
        if not (byte & 0x80):
            return val, bytes(raw)
        shift += 7
    raise ValueError("varint too long")


def read_varint_buf(data, i):
    val = 0
    for shift in range(0, 35, 7):
        if i >= len(data):
            raise ValueError("truncated varint")
        b = data[i]
        i += 1
        val |= (b & 0x7F) << shift
        if not (b & 0x80):
            return val, i
    raise ValueError("varint too long")


def mc_string(s):
    b = s.encode("utf-8")
    return enc_varint(len(b)) + b


def mc_packet(pid, payload=b""):
    body = enc_varint(pid) + payload
    return enc_varint(len(body)) + body


async def read_handshake(reader):
    length, length_raw = await read_varint_async(reader)
    if length <= 0 or length > 4096:
        raise ValueError("bad handshake length")
    body = await reader.readexactly(length)
    i = 0
    pid, i = read_varint_buf(body, i)
    if pid != 0:
        raise ValueError("not a handshake")
    proto, i = read_varint_buf(body, i)
    slen, i = read_varint_buf(body, i)
    if slen < 0 or slen > 255 or i + slen + 2 > len(body):
        raise ValueError("bad host")
    i += slen
    i += 2
    next_state, i = read_varint_buf(body, i)
    return next_state, proto, length_raw + body


async def serve_sleeping_status(reader, writer, protocol):
    length, _ = await read_varint_async(reader)
    body = await reader.readexactly(length)
    i = 0
    pid, i = read_varint_buf(body, i)
    if pid != 0x00:
        return
    payload = {
        "version": {"name": VERSION_NAME, "protocol": protocol},
        "players": {"max": max_players(), "online": 0},
        "description": {"text": SLEEPING_MOTD},
    }
    writer.write(mc_packet(0x00, mc_string(json.dumps(payload, ensure_ascii=False))))
    await writer.drain()
    try:
        length, _ = await asyncio.wait_for(read_varint_async(reader), 3.0)
        body = await asyncio.wait_for(reader.readexactly(length), 3.0)
        i = 0
        pid, i = read_varint_buf(body, i)
        if pid == 0x01 and len(body) - i == 8:
            writer.write(mc_packet(0x01, body[i:i + 8]))
            await writer.drain()
    except (asyncio.TimeoutError, asyncio.IncompleteReadError, ConnectionError, ValueError):
        pass


async def wait_backend(timeout=15.0):
    deadline = time.monotonic() + timeout
    while True:
        try:
            return await asyncio.open_connection(BACKEND_HOST, BACKEND_PORT)
        except OSError:
            if time.monotonic() >= deadline:
                raise
            await asyncio.sleep(0.1)


async def proxy_to_backend(reader, writer, initial):
    br, bw = await wait_backend()
    try:
        bw.write(initial)
        await bw.drain()

        async def pump(src, dst):
            try:
                while True:
                    data = await src.read(65536)
                    if not data:
                        break
                    dst.write(data)
                    await dst.drain()
            except (ConnectionError, OSError, asyncio.CancelledError):
                pass
            finally:
                try:
                    if dst.can_write_eof():
                        dst.write_eof()
                except Exception:
                    pass

        await asyncio.gather(pump(reader, bw), pump(br, writer))
    finally:
        try:
            bw.close()
        except Exception:
            pass


async def _rcon_exec(port, password, cmd):
    reader, writer = await asyncio.open_connection(RCON_HOST, port)
    try:
        async def send(req_id, ptype, payload):
            body = payload.encode("utf-8") + b"\x00\x00"
            writer.write(struct.pack("<iii", 8 + len(body), req_id, ptype) + body)
            await writer.drain()

        async def recv():
            (length,) = struct.unpack("<i", await reader.readexactly(4))
            if length < 10 or length > 1 << 20:
                raise ValueError("bad rcon packet")
            data = await reader.readexactly(length)
            rid, _ptype = struct.unpack("<ii", data[:8])
            return rid, data[8:-2].decode("utf-8", "replace")

        await send(1, 3, password)
        rid, _ = await recv()
        if rid == -1:
            return None
        await send(2, 2, cmd)
        _rid, body = await recv()
        return body
    finally:
        writer.close()
        try:
            await writer.wait_closed()
        except Exception:
            pass


async def rcon_command(cmd, timeout=5.0):
    try:
        props = read_props()
        if props.get("enable-rcon", "false").lower() != "true":
            return None
        port = int(props.get("rcon.port", "25575"))
        return await asyncio.wait_for(
            _rcon_exec(port, props.get("rcon.password", ""), cmd), timeout
        )
    except Exception:
        return None


def player_count(text):
    if not text:
        return None
    m = PLAYER_RE.search(text)
    return int(m.group(1)) if m else None


class ServerControl:
    def __init__(self):
        self.wake_lock = asyncio.Lock()
        self.asleep = False
        self.frozen_pid = None
        self.login_connections = 0
        self.idle_since = time.monotonic()

    async def ensure_awake(self):
        async with self.wake_lock:
            if self.asleep:
                if send_signal(signal.SIGCONT):
                    log("SIGCONT sent to server")
                self.asleep = False
                self.frozen_pid = None
            self.idle_since = time.monotonic()

    async def try_sleep(self):
        async with self.wake_lock:
            if self.asleep or self.login_connections > 0:
                return
            pid = read_pid()
            if pid is None:
                return
            text = await rcon_command("list")
            if player_count(text) != 0 or self.login_connections > 0:
                self.idle_since = time.monotonic()
                return
            if time.monotonic() - self.idle_since < IDLE_SECONDS:
                return
            log("idle; flushing world")
            await rcon_command("save-all flush", timeout=30.0)
            await asyncio.sleep(1.0)
            if self.login_connections > 0:
                self.idle_since = time.monotonic()
                return
            text = await rcon_command("list")
            if player_count(text) != 0 or self.login_connections > 0:
                self.idle_since = time.monotonic()
                return
            if send_signal(signal.SIGSTOP):
                self.asleep = True
                self.frozen_pid = read_pid()
                log(f"no players; SIGSTOP sent to pid {self.frozen_pid}")


async def watcher(ctrl):
    while True:
        await asyncio.sleep(POLL_SECONDS)
        if ctrl.asleep:
            cur = read_pid()
            if cur != ctrl.frozen_pid:
                log("server pid changed or stopped; clearing sleep state")
                ctrl.asleep = False
                ctrl.frozen_pid = None
                send_signal(signal.SIGCONT)
                ctrl.idle_since = time.monotonic()
            continue
        if ctrl.login_connections > 0:
            ctrl.idle_since = time.monotonic()
            continue
        n = player_count(await rcon_command("list"))
        if n is None:
            continue
        if n > 0:
            ctrl.idle_since = time.monotonic()
            continue
        await ctrl.try_sleep()


async def handle_client(ctrl, reader, writer):
    try:
        next_state, protocol, raw = await asyncio.wait_for(read_handshake(reader), 10.0)
    except Exception:
        writer.close()
        return
    try:
        if next_state == 1:
            if ctrl.asleep:
                await asyncio.wait_for(serve_sleeping_status(reader, writer, protocol), 10.0)
            else:
                await proxy_to_backend(reader, writer, raw)
            return
        ctrl.login_connections += 1
        ctrl.idle_since = time.monotonic()
        try:
            await ctrl.ensure_awake()
            await proxy_to_backend(reader, writer, raw)
        finally:
            ctrl.login_connections -= 1
    except Exception as exc:
        log(f"connection closed: {type(exc).__name__}")
    finally:
        try:
            writer.close()
        except Exception:
            pass


async def main():
    ctrl = ServerControl()
    send_signal(signal.SIGCONT)
    stop = asyncio.Event()
    loop = asyncio.get_running_loop()
    for sig in (signal.SIGTERM, signal.SIGINT):
        loop.add_signal_handler(sig, stop.set)
    server = await asyncio.start_server(
        lambda r, w: handle_client(ctrl, r, w),
        LISTEN_HOST,
        LISTEN_PORT,
        reuse_address=True,
    )
    log(f"listening on {LISTEN_HOST}:{LISTEN_PORT} -> {BACKEND_HOST}:{BACKEND_PORT}")
    watch_task = asyncio.create_task(watcher(ctrl))
    await stop.wait()
    log("shutting down")
    send_signal(signal.SIGCONT)
    watch_task.cancel()
    server.close()
    await server.wait_closed()


if __name__ == "__main__":
    asyncio.run(main())

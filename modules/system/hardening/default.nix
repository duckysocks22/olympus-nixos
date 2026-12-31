_: {
  flake.nixosModules.systemHarden =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      boot.blacklistedKernelModules = [
        "ax25"
        "netrom"
        "rose"
        "dccp"
        "sctp"
        "rds"
        "tipc"
        "n_hdlc"
        "can"
        "bluetooth"
        "firewire-core"

        "adfs"
        "affs"
        "bfs"
        "befs"
        "cramfs"
        "efs"
        "erofs"
        "exofs"
        "freevxfs"
        "f2fs"
        "hfs"
        "hpfs"
        "jfs"
        "minix"
        "nilfs2"
        "ntfs"
        "omfs"
        "qnx4"
        "qnx6"
        "sysv"
        "ufs"
      ];

      boot.kernelParams = [
        "slab_nomerge"

        "page_poison=1"

        "page_alloc.shuffle=1"

        "init_on_alloc=1"

        "init_on_free=1"

        "debugfs=off"
      ];

      boot.kernel.sysctl = {
        "kernel.kptr_restrict" = "2";
        "kernel.perf_event_paranoid" = "3";
        "net.core.bpf_jit_enable" = true;
        "kernel.io_uring_disabled" = 2;
        "net.ipv4.conf.all.log_martians" = true;
        "net.ipv4.conf.all.rp_filter" = "1";
        "net.ipv4.conf.default.log_martians" = true;
        "net.ipv4.conf.default.rp_filter" = "1";
        "net.ipv4.icmp_echo_ignore_broadcasts" = true;
        "net.ipv4.conf.all.accept_redirects" = false;
        "net.ipv4.conf.all.secure_redirects" = false;
        "net.ipv4.conf.default.accept_redirects" = false;
        "net.ipv4.conf.default.secure_redirects" = false;
        "net.ipv6.conf.all.accept_redirects" = false;
        "net.ipv6.conf.default.accept_redirects" = false;
        "net.ipv4.conf.all.send_redirects" = false;
        "net.ipv4.conf.default.send_redirects" = false;
      };

      environment.memoryAllocator.provider = "graphene-hardened";

      # redis aborts in malloc_usable_size (jemalloc) under a preloaded allocator
      services.redis.package = lib.mkIf (
        config.environment.memoryAllocator.provider != "libc"
      ) pkgs.redis-libc-malloc;

      # kpti breaks some games/proton; kept off intentionally
      security.forcePageTableIsolation = false;

      security.apparmor.enable = true;
      security.apparmor.killUnconfinedConfinables = true;
    };
}

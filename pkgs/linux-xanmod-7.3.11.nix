# Local XanMod 7.3.11 pin for p53. Modeled on the pinned nixpkgs package at
# pkgs/os-specific/linux/kernel/xanmod-kernels.nix (nixpkgs rev 23bf3288).
#
# Upstream release: 7.3.11-xanmod1 (Linux 7.3.11 + XanMod patches)
# https://gitlab.com/xanmod/linux/-/releases/7.3.11-xanmod1
# Archive (fetchFromGitLab endpoint):
# https://gitlab.com/api/v4/projects/xanmod%2Flinux/repository/archive.tar.gz?sha=7.3.11-xanmod1
# Tarball SHA-256 (nix store prefetch-file --json):
# sha256-nILB9lXI9vPsbllZIyhIfuATNdRxp23M7Z8GWju15hI=
# fetchzip/unpacked SHA-256 (fetchFromGitLab hash):
# sha256-Yr2Xi/FoP7sALkaqLNTWkaLT9cUxmq0KBq1WafKjIDs=
{
  lib,
  stdenv,
  fetchFromGitLab,
  buildLinux,
  kernelPatches,
  ...
}@args:

let
  version = "7.3.11";
  suffix = "xanmod1";
in
buildLinux (
  args
  // rec {
    inherit version;
    pname = "linux-xanmod";
    modDirVersion = lib.versions.pad 3 "${version}-${suffix}";

    src = fetchFromGitLab {
      owner = "xanmod";
      repo = "linux";
      rev = modDirVersion;
      hash = "sha256-Yr2Xi/FoP7sALkaqLNTWkaLT9cUxmq0KBq1WafKjIDs=";
    };

    structuredExtraConfig =
      with lib.kernel;
      {
        # CPUFreq governor Performance
        CPU_FREQ_DEFAULT_GOV_PERFORMANCE = lib.mkOverride 60 yes;
        CPU_FREQ_DEFAULT_GOV_SCHEDUTIL = lib.mkOverride 60 no;

        # Preemption
        PREEMPT = lib.mkOverride 60 yes;

        # Google's BBRv3 TCP congestion Control
        TCP_CONG_BBR = yes;
        DEFAULT_BBR = yes;

        # Preemptive tickless idle kernel
        HZ = freeform "250";
        HZ_250 = yes;
        NO_HZ = no;
        NO_HZ_FULL = lib.mkOverride 60 no;
        NO_HZ_IDLE = yes;

        # CPU idle governors favored
        CPU_IDLE_GOV_HALTPOLL = yes; # Already enabled
        CPU_IDLE_GOV_LADDER = yes;
        CPU_IDLE_GOV_TEO = yes;

        # RCU_BOOST and RCU_EXP_KTHREAD
        RCU_EXPERT = yes;
        RCU_FANOUT = freeform "64";
        RCU_FANOUT_LEAF = freeform "16";
        RCU_BOOST = yes;
        RCU_BOOST_DELAY = freeform "0";
        RCU_EXP_KTHREAD = yes;
        RCU_NOCB_CPU = yes;
        RCU_DOUBLE_CHECK_CB_TIME = yes;

        # x86 features
        X86_FRED = yes;
        X86_POSTED_MSI = yes;

        # Canonical's Android Binder IPC driver, built as module
        ANDROID_BINDER_IPC = lib.mkOverride 60 module;
        ANDROID_BINDERFS = lib.mkOverride 60 module;
      }
      // lib.optionalAttrs (lib.versionOlder (lib.versions.majorMinor version) "7.0") {
        PREEMPT_VOLUNTARY = lib.mkOverride 60 no;
      }
      // lib.optionalAttrs (lib.versionAtLeast (lib.versions.majorMinor version) "6.13") {
        # Lazy preemption
        PREEMPT = lib.mkOverride 70 no;
        PREEMPT_LAZY = yes;
      };

    isLTS = args.isLTS or false;

    extraMeta = {
      branch = lib.versions.majorMinor version;
      maintainers = with lib.maintainers; [
        moni
        lovesegfault
        atemu
        zzzsy
        eljamm
      ];
      teams = [ ];
      description = "Built with custom settings and new features built to provide a stable, responsive and smooth desktop experience";
      broken = stdenv.hostPlatform.isAarch64;
    };
  }
  // (args.argsOverride or { })
)

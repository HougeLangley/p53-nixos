# Local nixpkgs overlay: pin XanMod 7.3.11 from pkgs/linux-xanmod-7.3.11.nix
# instead of waiting for nixpkgs' linux_xanmod_latest update.
final: prev:
let
  xanmod7311 = prev.callPackage ../pkgs/linux-xanmod-7.3.11.nix {
    kernelPatches = [
      prev.kernelPatches.bridge_stp_helper
      prev.kernelPatches.request_key_helper
    ];
  };
in
{
  linux_xanmod_latest = xanmod7311;
  linux_xanmod_stable = xanmod7311;
}

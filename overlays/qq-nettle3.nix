# Local compatibility shim for the 2026-12-26 nixpkgs nettle 4.0 bump:
# QQ's bundled librtmp.so still links libhogweed.so.6 / libnettle.so.8,
# while nixpkgs now provides nettle 4.0 (libhogweed.so.7 / libnettle.so.9).
# Keep QQ working by making the nettle 3.10 libraries visible to
# autoPatchelf and the runtime wrapper until QQ bundles or expects nettle 4.
final: prev:
{
  qq = prev.qq.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ prev.nettle_3 ];
    runtimeDependencies = (old.runtimeDependencies or [ ]) ++ [ prev.nettle_3 ];
  });
}

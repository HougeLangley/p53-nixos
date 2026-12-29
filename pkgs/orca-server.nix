{ lib, stdenv, fetchurl }:

stdenv.mkDerivation rec {
  pname = "orca-server";
  version = "1.4.326";

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-server-linux-x64.tar.gz";
    hash = "sha256-/jQn4IV42UcqtV+g1Bfw/P9wtgiZg5p27yZkRr+uNSk=";
  };

  # The tarball bundles its own Node runtime and native helpers. Keep its
  # binaries and launcher layout untouched; the Nix sandbox does not need to
  # strip or patch them (NixOS provides /lib64/ld-linux and nix-ld).
  dontUnpack = true;
  dontStrip = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    tar -xzf $src --strip-components=1 -C $out
    runHook postInstall
  '';

  meta = with lib; {
    description = "Orca headless server (orcad) and orca-ide CLI";
    homepage = "https://orca.dev";
    license = licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "orca-ide";
  };
}

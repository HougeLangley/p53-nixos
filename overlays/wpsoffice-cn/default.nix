final: prev:
let
  inherit (prev) lib;
  sources = import ./sources.nix;

  # The official WPS CDN rejects unsigned downloads. nixpkgs' wpsoffice-cn
  # fetcher signs the URL with a Unix timestamp and
  #   k = md5(SECURITY_KEY + path-after-origin + timestamp)
  # Keep the same mechanism while overriding version/url/hash locally.
  src = final.runCommandLocal "wpsoffice-cn-${sources.version}.deb" {
    outputHashAlgo = "sha256";
    outputHash = sources.sha256;

    nativeBuildInputs = [
      final.curl
      final.coreutils
    ];

    impureEnvVars = lib.fetchers.proxyImpureEnvVars;
    SSL_CERT_FILE = "${final.cacert}/etc/ssl/certs/ca-bundle.crt";
  } ''
    readonly SECURITY_KEY="7f8faaaa468174dc1c9cd62e5f218a5b"
    timestamp10=$(date '+%s')
    md5hash=($(printf '%s' "$SECURITY_KEY${lib.removePrefix "https://wps-linux-personal.wpscdn.cn" sources.url}$timestamp10" | md5sum))

    curl --retry 3 --retry-delay 3 "${sources.url}?t=$timestamp10&k=$md5hash" > $out
  '';
in
{
  wpsoffice-cn = prev.wpsoffice-cn.overrideAttrs (old: {
    version = sources.version;
    inherit src;

    # Unlike 29183, 30327 adds wps-office-diagnostictool.desktop: its Exec
    # points straight to /opt/kingsoft/wps-office/... and it has no /usr/bin/
    # prefix, so nixpkgs' `substituteInPlace --replace-fail /usr/bin/ ""`
    # aborts. Rewrite both prefixes tolerantly while keeping the rest of the
    # upstream recipe and meta (including the unfree license) untouched.
    installPhase = ''
      runHook preInstall

      mkdir -p $out

      cp -r opt $out
      cp -r usr/{bin,share} $out

      for i in $out/bin/*; do
        substituteInPlace $i \
          --replace-fail /opt/kingsoft/wps-office $out/opt/kingsoft/wps-office
      done

      for i in $out/share/applications/*; do
        substituteInPlace $i \
          --replace /usr/bin/ "" \
          --replace /opt/kingsoft/wps-office $out/opt/kingsoft/wps-office
      done

      runHook postInstall
    '';
  });
}

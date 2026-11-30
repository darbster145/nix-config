{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "1.21.4";
  sources = {
    x86_64-linux = {
      platform = "linux_amd64";
      hash = "sha256-71us7KNmb1Xyx5V1tJo52rkbhemvV/YsMpqAFLwVnN0=";
    };
    aarch64-linux = {
      platform = "linux_arm64";
      hash = "sha256-uQO5GtDnRrmg0K7pdBZAHOL1Rp6lU0OfDhbttBbatQQ=";
    };
    x86_64-darwin = {
      platform = "darwin_amd64";
      hash = "sha256-2yB9tU58/0PVwlg2SQPqfniZIMwL3RIKsLeDooC96OY=";
    };
    aarch64-darwin = {
      platform = "darwin_arm64";
      hash = "sha256-FLgY5CafeWV/RwEvKyFGqcP1k/qbx2dGSleSRMXBqwg=";
    };
  };
  source =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "Unsupported Radar platform: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "radar-bin";
  inherit version;

  src = fetchurl {
    url = "https://github.com/skyhook-io/radar/releases/download/v${version}/radar_v${version}_${source.platform}.tar.gz";
    inherit (source) hash;
  };

  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  passthru.updateScript = ./update.sh;

  installPhase = ''
    runHook preInstall
    install -Dm755 kubectl-radar "$out/bin/kubectl-radar"
    ln -s kubectl-radar "$out/bin/radar"
    install -Dm644 LICENSE "$out/share/licenses/radar-bin/LICENSE"
    runHook postInstall
  '';

  meta = {
    description = "Kubernetes dashboard with topology, events, Helm, GitOps, and MCP support";
    homepage = "https://github.com/skyhook-io/radar";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "radar";
  };
}

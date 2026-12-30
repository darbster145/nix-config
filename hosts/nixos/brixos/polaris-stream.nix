{ inputs, pkgs, ... }:

{
  # Upstream's overlay builds polaris-stream from the pinned release, following
  # this host's nixpkgs.config.cudaSupport (off here).
  nixpkgs.overlays = [ inputs.polaris.overlays.default ];

  services.polaris-stream = {
    enable = true;
    # v1.5.0.1 ships a stale web UI npmDepsHash; upstream fixed it on master in a682a99.
    # Drop this override once the pinned release includes that commit.
    package = pkgs.polaris-stream.overrideAttrs (old: {
      ui = old.ui.overrideAttrs (ui: {
        npmDeps = pkgs.fetchNpmDeps {
          inherit (ui) src;
          name = "${ui.pname}-${ui.version}-npm-deps";
          hash = "sha256-wZKn0eB85Mp8eVRv7CwI9Ox0VxrLlYsCFCXBVHleuwo=";
        };
      });
    });
    autoStart = true;
    openFirewall = false;

    settings = {
      port = 48989;
      sunshine_name = "brixos-polaris";
      # Encoder left on auto so Polaris can promote Vulkan Video on AMD and keep
      # private-compositor frames GPU-resident (VA-API always copies through RAM).
      linux_stream_mode = "windowed_stream";
      adaptive_bitrate_enabled = "enabled";
      hdr_mode = 0;
      color_range = 1;
      max_sessions = 2;
    };
  };

  # Only expose streaming ports over Tailscale.
  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [ 48984 48989 48990 49010 ];
    allowedUDPPorts = [ 48998 48999 49000 49010 ];
  };
}

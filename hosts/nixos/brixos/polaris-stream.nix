{ inputs, lib, pkgs, ... }:

let
  tcpPorts = [ 47984 47989 47990 48010 ];
  udpPorts = [ 47998 47999 48000 48010 ];
  portList = ports: lib.concatMapStringsSep "," toString ports;
in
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
      port = 47989;
      # Polaris classifies Tailscale's 100.64.0.0/10 as WAN. Restrict access below.
      origin_web_ui_allowed = "wan";
      upnp = "disabled";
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

  networking.firewall = {
    interfaces.tailscale0 = {
      allowedTCPPorts = tcpPorts;
      allowedUDPPorts = udpPorts;
    };
    # Limit Ethernet access to the local subnet, including for the admin UI.
    extraCommands = ''
      iptables -w -A nixos-fw -i enp7s0 -s 10.0.0.0/24 -p tcp -m multiport --dports ${portList tcpPorts} -j nixos-fw-accept
      iptables -w -A nixos-fw -i enp7s0 -s 10.0.0.0/24 -p udp -m multiport --dports ${portList udpPorts} -j nixos-fw-accept
    '';
  };
}

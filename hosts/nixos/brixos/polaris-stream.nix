{ ... }:

{
  services.polaris-stream = {
    enable = true;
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

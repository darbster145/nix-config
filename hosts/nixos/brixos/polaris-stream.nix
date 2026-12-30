{ ... }:

{
  services.polaris-stream = {
    enable = true;
    autoStart = true;
    openFirewall = false;

    settings = {
      port = 48989;
      sunshine_name = "brixos-polaris";
      encoder = "vaapi";
      headless_mode = "enabled";
      linux_use_cage_compositor = "enabled";
      linux_prefer_gpu_native_capture = "disabled";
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

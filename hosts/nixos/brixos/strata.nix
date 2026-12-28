{ ... }:

# Strata (https://github.com/Niko1221/Strata) serving Qwen4-35B-A3B on the RX 7900 XTX,
# as an OpenAI-compatible API at http://<brixos>:8080/v1 for Open WebUI.
# The image carries the engine and ROCm; model files live in /var/lib/strata.
# Strata creates the API key on first start: sudo cat /var/lib/strata/state/api-key
{
  virtualisation.podman.enable = true;
  virtualisation.oci-containers.backend = "podman";

  virtualisation.oci-containers.containers.strata = {
    image = "ghcr.io/niko1221/strata:0.2.44-rocm-gfx110x";
    ports = [ "8080:8080" ];
    volumes = [ "/var/lib/strata:/data" ];
    environment = {
      FAMILY = "qwen4-35b-a3b";
      MODEL = "balanced";
      # MCP tool definitions are large (Notion's alone are ~60k tokens); 64k overflowed.
      CONTEXT = "128k";
      VISION = "on";
      # "auto" never downloads a drafter; MTP is what makes it fast.
      DRAFTING = "mtp";
      TUNE = "skip";
      # vram-reserve-mib: leave VRAM free for Ollama's small models (system model + embeddings).
      # idle-unload: free the GPU and RAM after 15 min without requests (gaming); the next
      # request loads the model again.
      STRATA_SET = "vram-reserve-mib=5120 idle-unload=900";
    };
    extraOptions = [
      "--device=/dev/kfd"
      "--device=/dev/dri"
      "--ulimit=memlock=-1:-1"
      "--shm-size=2g"
      # Under the module's 120 s TimeoutStopSec, so Strata can unload cleanly.
      "--stop-timeout=110"
    ];
  };

  systemd.tmpfiles.rules = [ "d /var/lib/strata 0700 root root -" ];

  networking.firewall.allowedTCPPorts = [ 8080 ];
}

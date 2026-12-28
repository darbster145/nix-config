{ pkgs, inputs, ... }:

{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    # The main model is Qwen4-35B-A3B in Strata (strata.nix). While Strata is loaded it
    # leaves ~5 GB of VRAM, enough for the two small helpers below; the larger models
    # here are fallbacks for when Strata is unloaded.
    loadModels = [
      "qwen3.8:27b" # fallback: chat, coding, writing
      "gpt-oss:20b" # fallback: fast, tool use
      "qwen3.5:4b" # Open WebUI task model
      "nomic-embed-text" # Open WebUI RAG embeddings
    ];
    # Remove models not listed above.
    syncModels = true;
    rocmOverrideGfx = "11.0.0";
    environmentVariables = {
      HCC_AMDGPU_TARGET = "gfx1100";
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      # Keep the main model and the small helpers loaded together.
      OLLAMA_MAX_LOADED_MODELS = "3";
    };
    openFirewall = true;
    host = "0.0.0.0";
  };
}

{ pkgs, inputs, ... }:

{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    loadModels = [
      "qwen3.8:27b" # default: chat, coding, writing
      "gpt-oss:20b" # fast, tool use
      "gemma4:31b" # images, reasoning
      "gemma4:26b" # MoE: images, reasoning, faster than 31b
      "deepseek-ocr:3b" # OCR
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

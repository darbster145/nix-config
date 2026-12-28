{
  config,
  lib,
  pkgs,
  ...
}:

{
  sops.secrets.github_pat = { };
  sops.secrets.strata_api_key = { };

  home.packages = [
    pkgs.opencode-claude-auth
    pkgs.opencode-browse
    pkgs.cursor-cli
  ];

  programs.opencode = {
    enable = true;

    validateFiles.config = true;

    settings = {
      plugins = [
        "opencode-claude-auth@latest"
        "@rama_nigg/open-cursor"
      ];

      # Qwen4-35B-A3B served by Strata on brixos (hosts/nixos/brixos/strata.nix).
      providers.strata = {
        name = "Strata (brixos)";
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "http://10.0.0.100:8080/v1";
          apiKey = "{file:${config.sops.secrets.strata_api_key.path}}";
        };
        models.qwen4-35b-a3b = {
          modelID = "qwen4-35b-a3b-balanced";
          name = "Qwen4 35B A3B";
          capabilities = {
            tools = true;
            input = [
              "text"
              "image"
            ];
            output = [ "text" ];
          };
          compatibility.reasoningField = "reasoning_content";
          # Strata's context is 128k and it never truncates, so compact before input
          # plus output can overflow it.
          limit = {
            context = 131072;
            input = 98304;
            output = 32768;
          };
        };
      };

      mcp.servers = {
        github = {
          type = "remote";
          url = "https://api.githubcopilot.com/mcp/";
          oauth = false;
          headers = {
            Authorization = "Bearer {file:${config.sops.secrets.github_pat.path}}";
          };
        };

        radar = {
          type = "remote";
          url = "http://127.0.0.1:52551/mcp";
          oauth = false;
        };

        browse = {
          type = "local";
          command = [
            (lib.getExe pkgs.opencode-browse)
            "mcp"
          ];
        };
      };
    };
  };
}

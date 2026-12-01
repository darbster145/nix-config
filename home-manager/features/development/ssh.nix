{ config, ... }:

let
  # Hosts whose key passphrases are stored in the macOS keychain.
  keychain = {
    AddKeysToAgent = "yes";
    UseKeychain = true;
  };
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    includes = [ "${config.home.homeDirectory}/.colima/ssh_config" ];

    settings = {
      vmnix = {
        HostName = "10.0.0.105";
        User = "brad";
        IdentityFile = "~/.ssh/id_ed25519_nixos_vm";
      };

      mcgonagall = {
        HostName = "100.104.187.34";
        User = "mcgonagall";
        IdentityFile = "~/.ssh/id_ed25519_mcgonagall";
      };

      mason-mac-mini = keychain // {
        HostName = "mason-mac-mini";
        User = "brad";
        IdentityFile = "~/.ssh/id_ed25519_minis";
      };

      rudy-mac-mini = keychain // {
        HostName = "rudy-mac-mini";
        User = "ripplingadmin";
        IdentityFile = "~/.ssh/id_ed25519_minis";
        IdentitiesOnly = true;
      };

      "github.com" = keychain // {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/github_id_ed25519";
        IdentitiesOnly = true;
      };

      canvas = keychain // {
        HostName = "10.0.10.13";
        User = "canvas-admin";
        IdentityFile = "~/.ssh/canvas-key";
        IdentitiesOnly = true;
      };

      brixos = keychain // {
        HostName = "brixos";
        User = "brad";
        IdentityFile = "~/.ssh/github_id_ed25519";
        IdentitiesOnly = true;
      };

      truenas = keychain // {
        HostName = "truenas-scale";
        User = "admin";
        IdentityFile = "~/.ssh/github_id_ed25519";
        IdentitiesOnly = true;
      };

      # The socket path contains spaces, so it is quoted for ssh_config.
      "*".IdentityAgent = ''"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"'';
    };
  };
}

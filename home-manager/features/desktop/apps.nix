{ pkgs, lib, ... }:

{
  home.packages =
    with pkgs;
    [
      # Productivity
      obsidian # Note-taking and knowledge management

      # Security
      #bitwarden-desktop # Password manager
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      # Linux-only packages
      #libreoffice        # Office suite
      signal-desktop # Private messaging
      stable.proton-vpn
      jellyfin-media-player
      mpv
      adoptopenjdk-icedtea-web
    ];
}

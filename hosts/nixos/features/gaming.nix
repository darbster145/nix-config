{ config, pkgs, ... }:

let
  hyprctl = "${config.programs.hyprland.package}/bin/hyprctl";

  x3dMode = "/sys/bus/platform/drivers/amd_x3d_vcache/*/amd_x3d_mode";

  # GameMode start/end hook: Hyprland effects off while gaming, X3D CPUs prefer
  # the V-Cache CCD while gaming (frequency CCD otherwise), plus a notification.
  gamemodeHook = pkgs.writeShellScript "gamemode-hook" ''
    if [ "$1" = on ]; then effects=false; x3d=cache; else effects=true; x3d=frequency; fi

    for f in ${x3dMode}; do
      [ -w "$f" ] && echo "$x3d" > "$f"
    done

    ${hyprctl} eval "hl.config({
      animations = { enabled = $effects },
      decoration = { blur = { enabled = $effects }, shadow = { enabled = $effects } },
    })" > /dev/null 2>&1 || true

    ${pkgs.libnotify}/bin/notify-send -a GameMode -i input-gaming \
      "GameMode $1" "Hyprland effects $([ "$1" = on ] && echo paused || echo restored)$(cat ${x3dMode} 2>/dev/null | ${pkgs.gnused}/bin/sed 's/^/, X3D: /')"
  '';
in
{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    protontricks.enable = true;
  };

  # Launch games with `gamemoderun %command%` in Steam to use this.
  programs.gamemode = {
    enable = true;
    settings = {
      general.renice = 10;
      custom = {
        start = "${gamemodeHook} on";
        end = "${gamemodeHook} off";
      };
    };
  };

  users.users.brad.extraGroups = [ "gamemode" ];

  hardware.uinput.enable = true;

  # Let the gamemode group switch the X3D V-Cache preference from the hook above.
  services.udev.extraRules = ''
    KERNEL=="uinput", MODE="0660", GROUP="input", SYMLINK+="uinput"
    ACTION=="add|bind", SUBSYSTEM=="platform", DRIVER=="amd_x3d_vcache", RUN+="${pkgs.coreutils}/bin/chgrp gamemode /sys%p/amd_x3d_mode", RUN+="${pkgs.coreutils}/bin/chmod 0664 /sys%p/amd_x3d_mode"
  '';

  environment.systemPackages = with pkgs; [
    goverlay
    heroic
    mangohud
  ];
}

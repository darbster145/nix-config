{ ... }:

{
  # LACT for the BrixOS AMD GPU (XFX Merc 310 RX 7900 XTX).
  # Requires hardware.amdgpu.overdrive (set in brixos/configuration.nix).
  # Settings are managed declaratively, so the LACT GUI can't save changes;
  # tune in the GUI with this module's settings removed, then copy the values here.
  services.lact = {
    enable = true;
    settings = {
      version = 7;
      daemon = {
        log_level = "info";
        admin_group = "wheel";
        disable_clocks_cleanup = false;
      };
      apply_settings_timer = 5;
      gpus."1002:744C-1EAE:7901-0000:03:00.0" = {
        # Watercooled: no fan control.
        fan_control_enabled = false;
        performance_level = "manual";
        # 3D_FULL_SCREEN: keeps clocks up under load for steadier frametimes.
        power_profile_mode_index = 1;

        # Tested 2026-12-23 with memtest_vulkan + FurMark (steady and pstep loads).
        # Power limit: card maximum (stock 327 W). Perf/W was flat from 300-402 W,
        # so a lower cap only trades performance for temperature.
        power_cap = 402.0;
        # Undervolt: at 3200 MHz, -175 passed and -200 gave compute errors
        # (-250 hung the GPU). -150 leaves margin for games.
        voltage_offset = -150;
        # Max core clock in MHz (stock 2880). Heavy loads hit the power limit first;
        # this only lets lighter loads boost higher (~3100 MHz observed).
        max_core_clock = 3200;
        # VRAM clock in MHz (stock 1250). Bandwidth peaked at 1325; 1350 regressed (error correction).
        max_memory_clock = 1325;
      };
      current_profile = null;
      auto_switch_profiles = false;
    };
  };
}

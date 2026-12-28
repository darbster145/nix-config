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
        # Undervolt: -200 passed stress tests, -250 crashed (GPU reset).
        # -150 + 2950 MHz still hung in Stalker 2 (UE5) on 2026-12-24; backed off.
        voltage_offset = -75;
        # Max core clock in MHz (stock 2880). Heavy loads hit the power limit first.
        max_core_clock = 2880;
        # VRAM clock in MHz (stock 1250). Bandwidth peaked at 1325; 1350 regressed (error correction).
        max_memory_clock = 1325;
      };
      current_profile = null;
      auto_switch_profiles = false;
    };
  };
}

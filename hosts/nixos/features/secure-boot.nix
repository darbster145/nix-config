# Limine with optional Secure Boot (own keys via sbctl). Together with the
# systemd initrd this lets LUKS volumes unlock from the TPM.
#
# Rollout per host:
#   1. Import this module and boot on Limine with secureBoot.enable = false.
#   2. sudo sbctl create-keys; put the firmware in Setup Mode;
#      sudo sbctl enroll-keys --microsoft --firmware-builtin
#   3. Set boot.loader.limine.secureBoot.enable = true in the host, rebuild,
#      check `sudo sbctl verify`, then turn Secure Boot on in the firmware.
#   4. Enroll the TPM, bound to Secure Boot state (PCR 7) and to PCR 15 still
#      being zero, so the key can only be released once per boot:
#        sudo systemd-cryptenroll --tpm2-device=auto \
#          --tpm2-pcrs=7+15:sha256=0000000000000000000000000000000000000000000000000000000000000000 <luks-device>
#        sudo systemd-cryptenroll --recovery-key <luks-device>
#      LUKS devices also need crypttabExtraOpts = [ "tpm2-device=auto" "tpm2-measure-pcr=yes" ].
{ lib, pkgs, ... }:

{
  boot.loader = {
    systemd-boot.enable = lib.mkForce false;
    efi.canTouchEfiVariables = lib.mkDefault true;
    limine = {
      enable = true;
      maxGenerations = lib.mkDefault 10;
      secureBoot.enable = lib.mkDefault false;
    };
  };

  environment.systemPackages = [ pkgs.sbctl ];
}

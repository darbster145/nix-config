{ pkgs, ... }:

{
  systemd.services.iscsi-login-games = {
    description = "Login to iSCSI target iqn.2005-10.org.freenas.ctl:games";
    after = [
      "network.target"
      "iscsid.service"
    ];
    wants = [ "iscsid.service" ];
    serviceConfig = {
      ExecStartPre = "${pkgs.openiscsi}/bin/iscsiadm -m discovery -t sendtargets -p 10.0.0.3";
      ExecStart = "${pkgs.openiscsi}/bin/iscsiadm -m node -T iqn.2005-10.org.freenas.ctl:games -p 10.0.0.3 --login";
      ExecStop = "${pkgs.openiscsi}/bin/iscsiadm -m node -T iqn.2005-10.org.freenas.ctl:games -p 10.0.0.3 --logout";
      SuccessExitStatus = 15; # ISCSI_ERR_SESS_EXISTS: already logged in
      Restart = "on-failure";
      RemainAfterExit = true;
    };
    wantedBy = [ "multi-user.target" ];
  };

  systemd.services.iscsi-login-games-fast = {
    description = "Login to iSCSI target iqn.2005-10.org.freenas.ctl:games-fast";
    after = [
      "network.target"
      "iscsid.service"
    ];
    wants = [ "iscsid.service" ];
    serviceConfig = {
      ExecStartPre = "${pkgs.openiscsi}/bin/iscsiadm -m discovery -t sendtargets -p 10.0.0.3";
      ExecStart = "${pkgs.openiscsi}/bin/iscsiadm -m node -T iqn.2005-10.org.freenas.ctl:games-fast -p 10.0.0.3 --login";
      ExecStop = "${pkgs.openiscsi}/bin/iscsiadm -m node -T iqn.2005-10.org.freenas.ctl:games-fast -p 10.0.0.3 --logout";
      SuccessExitStatus = 15; # ISCSI_ERR_SESS_EXISTS: already logged in
      Restart = "on-failure";
      RemainAfterExit = true;
    };
    wantedBy = [ "multi-user.target" ];
  };

  fileSystems."/home/brad/Games" = {
    device = "/dev/disk/by-uuid/B660927760923E55";
    fsType = "ntfs3";
    options = [
      "_netdev"
      "nofail"
      "x-systemd.requires=iscsi-login-games.service"
      "windows_names"
      #"noacsrules"
      "uid=1000"
      "force"
    ];
  };

  fileSystems."/home/brad/GamesFast" = {
    device = "/dev/disk/by-uuid/7eb0f133-6329-49e5-93cd-a001ed907939";
    fsType = "ext4";
    options = [
      "_netdev"
      "nofail"
      "x-systemd.requires=iscsi-login-games-fast.service"
      "noatime"
    ];
  };
}

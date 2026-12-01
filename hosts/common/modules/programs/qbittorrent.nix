{pkgs, ...}: {
  environment.systemPackages = [pkgs.qbittorrent];

  xdg.mime.defaultApplications = {
    "x-scheme-handler/magnet" = "org.qbittorrent.qBittorrent.desktop";
    "application/x-bittorrent" = "org.qbittorrent.qBittorrent.desktop";
  };

  programs.firejail = {
    enable = true;
    wrappedBinaries.qbittorrent = {
      executable = "${pkgs.qbittorrent}/bin/qbittorrent";
      profile = pkgs.runCommand "qbittorrent-firejail-profile" {} ''
        sed -e 's|^dbus-user none$|dbus-user filter\ndbus-user.own org.qbittorrent.qBittorrent\ndbus-user.talk org.kde.StatusNotifierWatcher\ndbus-user.talk org.freedesktop.Notifications|' \
          ${pkgs.firejail}/etc/firejail/qbittorrent.profile > $out
      '';
      extraArgs = ["--env=PATH=${pkgs.python3}/bin:/run/current-system/sw/bin"];
    };
  };

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };
}

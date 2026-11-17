{pkgs, ...}: {
  environment.systemPackages = [pkgs.stable.pritunl-client];

  systemd.packages = [pkgs.stable.pritunl-client];
  systemd.services.pritunl-client.wantedBy = ["multi-user.target"];
}

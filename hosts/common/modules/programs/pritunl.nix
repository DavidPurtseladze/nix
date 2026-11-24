{pkgs, ...}: {
  environment.systemPackages = [pkgs.pritunl-client];

  systemd.packages = [pkgs.pritunl-client];
  systemd.services.pritunl-client.wantedBy = ["multi-user.target"];
}

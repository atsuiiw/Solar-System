# Caddy: reverse proxy on ports 80/443, so services get a name instead of an
# IP and port. Imported by saturn only. Names like adguard.lan are served by
# AdGuard Home's DNS rewrites (modules/adguardhome.nix), so they only resolve
# for clients using saturn as their DNS server.
#
#   browser ──► http://adguard.lan ──► Caddy :80 ──► 127.0.0.1:8080
#
# Hosts are plain http:// on purpose: .lan names can't get a public TLS
# certificate, and the "http://" prefix stops Caddy from trying to get one.
#
# To add a service: add a DNS rewrite for its name in adguardhome.nix, then a
# virtualHosts entry below.
{ config, ... }:
{
  services.caddy = {
    enable = true;
    openFirewall = true; # 80 and 443

    virtualHosts."http://adguard.lan".extraConfig = ''
      reverse_proxy 127.0.0.1:8080
    '';

    virtualHosts."http://home.lan".extraConfig = ''
      reverse_proxy 127.0.0.1:${toString config.services.homepage-dashboard.listenPort}
    '';

    virtualHosts."http://status.lan".extraConfig = ''
      reverse_proxy 127.0.0.1:${config.services.uptime-kuma.settings.PORT}
    '';

    virtualHosts."http://paperless.lan".extraConfig = ''
      reverse_proxy 127.0.0.1:${toString config.services.paperless.port}
    '';
  };
}

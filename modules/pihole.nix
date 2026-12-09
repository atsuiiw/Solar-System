# Pi-hole: network-wide ad-blocking DNS for the LAN and the tailnet.
# Imported by saturn only. Clients use it once the router's DHCP hands out
# saturn's address as the DNS server (and Tailscale's global nameserver points
# at saturn's tailnet IP).
#
#   client ──► Pi-hole :53 ──► dnscrypt-proxy 127.0.0.1:5053 ──encrypted──► Quad9
#
# Config is read-only at runtime (NixOS default misc.readOnly = true): change
# lists, local names and allow/deny rules here, not in the web UI.
{ config, lib, ... }:
{
  # Lists are synced into Pi-hole by pihole-ftl-setup, which only runs when
  # pihole-ftl starts. Restart it on rebuild whenever the lists change, or new
  # lists would sit unused until the next reboot.
  systemd.services.pihole-ftl.restartTriggers = [
    (builtins.toJSON config.services.pihole-ftl.lists)
  ];

  # Encrypted upstream. Queries leave the machine as DNSCrypt/DoH, so the ISP
  # can't read or alter them. Quad9 "filter" variants also block malware
  # domains; no ECS, so your subnet isn't forwarded to other servers.
  services.dnscrypt-proxy = {
    enable = true;
    settings = {
      listen_addresses = [ "127.0.0.1:5053" ]; # 53 belongs to Pi-hole
      server_names = [
        "quad9-dnscrypt-ip4-filter-pri"
        "quad9-doh-ip4-port443-filter-pri"
      ];
      require_dnssec = true;
      require_nolog = true;
      require_nofilter = false; # Quad9's malware filter is wanted
      ipv6_servers = false;
    };
  };

  # The dnscrypt-proxy module makes this machine resolve through 127.0.0.1,
  # which is Pi-hole. Keep saturn on the router's DNS instead, so a broken
  # Pi-hole can't stop you from SSHing in and rebuilding.
  networking.nameservers = lib.mkForce [ ];

  services.pihole-ftl = {
    enable = true;
    openFirewallDNS = true; # 53/tcp+udp
    openFirewallWebserver = true; # dashboard, see pihole-web below
    queryLogDeleter.enable = true; # prune old queries so the DB doesn't grow forever

    # Blocklists, downloaded by Pi-hole and refreshed by `pihole -g`.
    lists = [
      {
        url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
        description = "StevenBlack unified hosts";
      }
      {
        url = "https://big.oisd.nl";
        description = "OISD big";
      }
      {
        # Adblock syntax (||domain^), so each entry also blocks its subdomains,
        # e.g. error trackers like *.ingest.sentry.io.
        url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
        description = "HaGeZi Pro";
      }
    ];

    settings.dns = {
      upstreams = [ "127.0.0.1#5053" ]; # dnscrypt-proxy above
      domainNeeded = true; # never forward bare names like "saturn" upstream
      expandHosts = true;

      # Answer the LAN and tailscale0 (tailnet clients aren't "one hop away",
      # so the default LOCAL mode would refuse them). Safe because port 53 is
      # only reachable from the LAN behind the router's NAT and from the tailnet.
      listeningMode = "ALL";

      # Local names, served to every client. These are LAN addresses, so they
      # only work at home.
      hosts = [
        "192.168.1.65 saturn.lan pihole.lan"
      ];
    };
  };

  # Dashboard at http://192.168.1.65:8080/admin. Port 8080 leaves 80/443 free
  # for a reverse proxy later. No password is set: anyone on the LAN or tailnet
  # can view stats (settings stay read-only either way).
  services.pihole-web = {
    enable = true;
    hostName = "pihole.lan";
    ports = [ "8080" ];
  };
}

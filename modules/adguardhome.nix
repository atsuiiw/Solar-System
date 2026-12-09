# AdGuard Home: network-wide ad-blocking DNS for the LAN and the tailnet.
# Imported by saturn only. Clients use it once the router's DHCP hands out
# saturn's address as the DNS server (and Tailscale's global nameserver points
# at saturn's tailnet IP).
#
#   client ──► AdGuard Home :53 ──DNS-over-HTTPS──► Quad9
#
# Settings are fully declarative (mutableSettings = false): change lists, local
# names and allow/deny rules here, not in the web UI, or they'll be lost on the
# next restart. Query logs and stats are kept either way.
{ lib, ... }:
{
  # DNS for LAN and tailnet clients. openFirewall below only covers the web UI.
  networking.firewall.allowedTCPPorts = [ 53 ];
  networking.firewall.allowedUDPPorts = [ 53 ];

  # Keep saturn itself on the router's DNS, so a broken AdGuard Home can't stop
  # you from SSHing in and rebuilding.
  networking.nameservers = lib.mkForce [ ];

  services.adguardhome = {
    enable = true;
    mutableSettings = false;
    openFirewall = true; # web UI port below

    settings = {
      # Dashboard at http://adguard.lan (via Caddy, modules/caddy.nix), or
      # directly at http://192.168.1.65:8080 if DNS is broken. No users are
      # set, so there's no login: anyone on the LAN or tailnet can open it
      # (changes don't persist, see above).
      http.address = "0.0.0.0:8080";

      dns = {
        # All interfaces, so tailscale0 is answered too. Safe because port 53
        # is only reachable from the LAN behind the router's NAT and from the
        # tailnet.
        bind_hosts = [ "0.0.0.0" ];
        port = 53;

        # Encrypted upstream: the ISP can't read or alter queries. Quad9 also
        # blocks malware domains and doesn't forward your subnet (no ECS).
        upstream_dns = [ "https://dns.quad9.net/dns-query" ];
        # Plain DNS used only to resolve dns.quad9.net itself.
        bootstrap_dns = [
          "9.9.9.9"
          "149.112.112.112"
        ];
        enable_dnssec = true;
        cache_size = 4194304; # 4 MiB
      };

      filtering = {
        protection_enabled = true;
        filtering_enabled = true;

        # Local names, served to every client. These are LAN addresses, so they
        # only work at home.
        rewrites = [
          {
            domain = "saturn.lan";
            answer = "192.168.1.65";
            enabled = true;
          }
          {
            domain = "adguard.lan";
            answer = "192.168.1.65";
            enabled = true;
          }
          {
            domain = "home.lan";
            answer = "192.168.1.65";
            enabled = true;
          }
          {
            domain = "status.lan";
            answer = "192.168.1.65";
            enabled = true;
          }
          {
            domain = "paperless.lan";
            answer = "192.168.1.65";
            enabled = true;
          }
        ];
      };

      # Blocklists, downloaded and refreshed by AdGuard Home (every 24 h).
      # Each needs a unique id.
      filters = [
        {
          id = 1;
          enabled = true;
          name = "AdGuard DNS filter";
          url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
        }
        {
          id = 2;
          enabled = true;
          name = "StevenBlack unified hosts";
          url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
        }
        {
          id = 3;
          enabled = true;
          name = "OISD big";
          url = "https://big.oisd.nl";
        }
        {
          # Adblock syntax (||domain^), so each entry also blocks its
          # subdomains, e.g. error trackers like *.ingest.sentry.io.
          id = 4;
          enabled = true;
          name = "HaGeZi Pro";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
        }
      ];

      # Your own rules, in adblock syntax: "||example.com^" blocks,
      # "@@||example.com^" allows.
      user_rules = [ ];
    };
  };
}

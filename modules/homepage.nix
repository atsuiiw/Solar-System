# Homepage: a start page linking saturn's services, with live status and
# system stats. Imported by saturn only.
#
#   browser ──► http://home.lan ──► Caddy :80 ──► 127.0.0.1:8082
#
# Its port isn't opened in the firewall; Caddy (modules/caddy.nix) is the way
# in, and home.lan comes from AdGuard Home's DNS rewrites
# (modules/adguardhome.nix). Everything below is declarative: edit it here,
# the dashboard has no settings page.
#
# Widget reference: https://gethomepage.dev/widgets/
{ config, ... }:
let
  port = config.services.homepage-dashboard.listenPort;
in
{
  services.homepage-dashboard = {
    enable = true;
    # Host names the page accepts requests for; anything else is rejected.
    allowedHosts = "home.lan,localhost:${toString port},127.0.0.1:${toString port}";

    settings = {
      title = "saturn";
      theme = "dark";
      color = "slate";
      headerStyle = "clean";
      layout.Services = {
        style = "row";
        columns = 3;
      };
    };

    # Top bar.
    widgets = [
      {
        resources = {
          label = "saturn";
          cpu = true;
          memory = true;
          disk = "/";
          cputemp = true;
          uptime = true;
        };
      }
      {
        datetime = {
          text_size = "xl";
          format = {
            dateStyle = "long";
            timeStyle = "short";
            hour12 = false;
          };
        };
      }
    ];

    # Cards. `href` is the link you click; `siteMonitor` is checked from saturn
    # itself, so it uses localhost addresses.
    services = [
      {
        Services = [
          {
            "AdGuard Home" = {
              description = "Ad-blocking DNS";
              href = "http://adguard.lan";
              icon = "adguard-home.svg";
              siteMonitor = "http://127.0.0.1:8080";
              # Live stats: queries, blocked, % blocked. No credentials
              # needed, since the AdGuard UI has no login.
              widget = {
                type = "adguard";
                url = "http://127.0.0.1:8080";
              };
            };
          }
          {
            "Paperless-ngx" = {
              description = "Documents";
              href = "http://paperless.lan";
              icon = "paperless-ngx.svg";
              siteMonitor = "http://127.0.0.1:${toString config.services.paperless.port}";
            };
          }
          {
            "Uptime Kuma" = {
              description = "Monitoring and alerts";
              href = "http://status.lan";
              icon = "uptime-kuma.svg";
              siteMonitor = "http://127.0.0.1:${config.services.uptime-kuma.settings.PORT}";
            };
          }
        ];
      }
    ];

    bookmarks = [
      {
        Admin = [
          {
            Tailscale = [
              {
                abbr = "TS";
                href = "https://login.tailscale.com/admin/machines";
              }
            ];
          }
        ];
      }
    ];
  };
}

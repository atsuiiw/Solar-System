# Uptime Kuma: checks saturn's services every minute and notifies you when one
# goes down (and when it comes back). Imported by saturn only.
#
#   browser ──► http://status.lan ──► Caddy :80 ──► 127.0.0.1:3001
#
# Unlike the other services here, monitors and notification channels are set
# up in its web UI, not in Nix; they're stored in /var/lib/uptime-kuma.
# On first visit it asks you to create the admin account.
#
# It runs on saturn, so it can't tell you when saturn itself is down.
{ ... }:
{
  services.uptime-kuma = {
    enable = true;
    # Apprise adds ~100 extra notification services (ntfy, Matrix, Signal,
    # email providers, ...) on top of the built-in ones (Discord, Telegram,
    # LINE, email, ...).
    appriseSupport = true;
    settings = {
      HOST = "127.0.0.1"; # only reachable through Caddy
      PORT = "3001";
    };
  };
}

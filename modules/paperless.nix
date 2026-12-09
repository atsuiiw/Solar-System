# Paperless-ngx: scans, OCRs and indexes documents so they're searchable.
# Imported by saturn only.
#
#   browser ──► http://paperless.lan ──► Caddy :80 ──► 127.0.0.1:28981
#
# The web UI listens on localhost only; Caddy (modules/caddy.nix) is the way
# in, and the paperless.lan name comes from AdGuard Home's DNS rewrites
# (modules/adguardhome.nix).
#
# First-time setup, on saturn: create the admin account with
#   sudo paperless-manage createsuperuser
#
# Data lives in /var/lib/paperless (documents in media/, drop files to import
# into consume/). The database is a local PostgreSQL.
{ config, ... }:
{
  services.paperless = {
    enable = true;
    address = "127.0.0.1";
    port = 28981;

    # PostgreSQL instead of the default SQLite: handles concurrent workers
    # better and is what upstream recommends.
    database.createLocally = true;

    # Anyone on saturn can drop files into /var/lib/paperless/consume to have
    # them imported (e.g. over SSH or a scanner's network share later).
    consumptionDirIsPublic = true;

    settings = {
      # Must match the address you open in the browser, or logins fail the
      # CSRF check. Plain http: .lan names can't get a real certificate.
      PAPERLESS_URL = "http://paperless.lan";
      # Host names Paperless answers to; anything else gets 400 Bad Request.
      # Setting this replaces the default (just the PAPERLESS_URL host), so
      # paperless.lan is listed again. 127.0.0.1 lets Uptime Kuma and
      # Homepage check it directly on saturn.
      PAPERLESS_ALLOWED_HOSTS = "paperless.lan,127.0.0.1,localhost";

      # OCR languages (Tesseract codes, joined with +). The matching language
      # data is installed automatically.
      PAPERLESS_OCR_LANGUAGE = "tha+eng";

      PAPERLESS_TIME_ZONE = config.time.timeZone;

      # Pick up files dropped into consume/ subfolders too, and tag them with
      # the folder names.
      PAPERLESS_CONSUMER_RECURSIVE = true;
      PAPERLESS_CONSUMER_SUBDIRS_AS_TAGS = true;

      # Skip OCR when a PDF already has a text layer; much faster, and keeps
      # the original text intact.
      PAPERLESS_OCR_MODE = "skip";
    };

    # Daily export of all documents plus metadata to
    # /var/lib/paperless/export, in a format `document_importer` can restore.
    # Copy that folder off the machine to have a real backup.
    exporter.enable = true;
  };
}

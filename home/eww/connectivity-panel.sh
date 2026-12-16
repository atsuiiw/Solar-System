# Connectivity panel (waybar network icon): an eww popup with Wi-Fi,
# Bluetooth and volume controls. See home/eww/eww.yuck.
#   connectivity-panel [toggle]   open if closed, close if open
#   connectivity-panel open|close

is_open() {
    eww active-windows 2>/dev/null | grep -q '^connectivity:'
}

close() {
    eww close connectivity connectivity-backdrop >/dev/null 2>&1 || true
    eww update panel-open=false >/dev/null 2>&1 || true
}

open() {
    # Start the daemon on first use and wait until it answers.
    if ! eww ping >/dev/null 2>&1; then
        eww daemon
        for _ in $(seq 50); do
            eww ping >/dev/null 2>&1 && break
            sleep 0.1
        done
    fi
    eww update panel-open=true # starts the status polls
    # Backdrop first, so the panel stacks above it.
    eww open-many connectivity-backdrop connectivity
}

case "${1:-toggle}" in
    open) is_open || open ;;
    close) close ;;
    toggle) if is_open; then close; else open; fi ;;
    *) echo "usage: connectivity-panel [toggle|open|close]" >&2; exit 2 ;;
esac

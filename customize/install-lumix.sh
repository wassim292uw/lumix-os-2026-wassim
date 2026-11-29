#!/usr/bin/env bash
set -euo pipefail

# Run inside the Cubic chroot while building the customized ISO.
if [[ "${EUID}" -ne 0 ]]; then
  echo "Run this script as root (Cubic's chroot terminal is usually already root)." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_FILE="${SCRIPT_DIR}/packages.txt"
WALLPAPER_SRC="${SCRIPT_DIR}/wallpaper/Lumix-OS.svg"

[[ -f "$PKG_FILE" ]] || { echo "Missing package list: $PKG_FILE" >&2; exit 1; }
[[ -f "$WALLPAPER_SRC" ]] || { echo "Missing wallpaper: $WALLPAPER_SRC" >&2; exit 1; }

export DEBIAN_FRONTEND=noninteractive
apt-get update
mapfile -t PACKAGES < <(grep -Ev '^[[:space:]]*(#|$)' "$PKG_FILE")
apt-get install -y --no-install-recommends "${PACKAGES[@]}"

# Register Flathub for Discover. Apps are downloaded by the end user as needed.
flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# Apply dark defaults to newly created user accounts without replacing upstream IDs.
install -d -m 0755 /etc/skel/.config
cat > /etc/skel/.config/kdeglobals <<'EOF'
[General]
ColorScheme=BreezeDark

[KDE]
LookAndFeelPackage=org.kde.breeze.desktop
EOF

# Add the artwork to KDE's wallpaper directory; Plasma's panel remains at the bottom.
WALLPAPER_DIR="/usr/share/wallpapers/Lumix-OS/contents/images"
install -d -m 0755 "$WALLPAPER_DIR"
install -m 0644 "$WALLPAPER_SRC" "$WALLPAPER_DIR/1920x1080.svg"
cat > /usr/share/wallpapers/Lumix-OS/metadata.json <<'EOF'
{
  "KPlugin": {
    "Id": "Lumix-OS",
    "Name": "Lumix OS",
    "Description": "Dark blue Lumix OS wallpaper",
    "Version": "1.0",
    "License": "MIT",
    "Authors": [{ "Name": "Lumix OS contributors" }]
  }
}
EOF

# Change the visible OS name only; preserve technical IDs required by Ubuntu tools.
if [[ -f /etc/os-release ]]; then
  sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Lumix OS 1.0 (based on Kubuntu 24.04 LTS)"/' /etc/os-release
  sed -i 's/^NAME=.*/NAME="Lumix OS"/' /etc/os-release
fi

# First-login welcome notice for new local users.
install -d -m 0755 /etc/skel/.config/autostart
cat > /usr/local/bin/lumix-welcome <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
[[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]] || exit 0
command -v kdialog >/dev/null || exit 0
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
MARKER="${CONFIG_HOME}/lumix-welcome-shown"
[[ -e "$MARKER" ]] && exit 0
mkdir -p "$CONFIG_HOME"
printf 'Lumix OS first login\n' > "$MARKER"
kdialog --title "Welcome to Lumix OS" --msgbox "Welcome to Lumix OS.\n\nChoose your language and regional format in System Settings → Regional Settings. Use Discover to install apps and receive available software updates.\n\nThis community remix is based on Kubuntu and Ubuntu LTS." || true
EOF
chmod 0755 /usr/local/bin/lumix-welcome
cat > /etc/skel/.config/autostart/lumix-welcome.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Lumix OS Welcome
Comment=Welcome to Lumix OS
Exec=/usr/local/bin/lumix-welcome
OnlyShowIn=KDE;
X-KDE-autostart-after=panel
EOF

apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
echo "Lumix OS customization finished. Complete the Cubic wizard and test the ISO in a VM."

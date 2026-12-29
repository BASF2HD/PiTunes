#!/usr/bin/env bash
# PiTunes local HDMI/touchscreen display: Chromium fullscreen on http://127.0.0.1.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root: sudo $0"
  exit 1
fi

KIOSK_USER="${KIOSK_USER:-pi}"

echo "Installing minimal kiosk stack..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  xserver-xorg x11-xserver-utils xinit openbox chromium lightdm feh accountsservice

if ! id "${KIOSK_USER}" >/dev/null 2>&1; then
  echo "Kiosk user does not exist: ${KIOSK_USER}" >&2
  exit 1
fi
for group in video input render autologin nopasswdlogin; do
  getent group "${group}" >/dev/null 2>&1 && usermod -aG "${group}" "${KIOSK_USER}"
done

install -d -m 0755 "/home/${KIOSK_USER}/.config/openbox"
cat >"/home/${KIOSK_USER}/.config/openbox/autostart" <<'EOF'
#!/bin/bash
export DISPLAY="${DISPLAY:-:0}"
xsetroot -solid '#08080f' 2>/dev/null || true
xset s off 2>/dev/null || true
xset s 0 0 2>/dev/null || true
xset dpms 0 0 0 2>/dev/null || true
xset -dpms 2>/dev/null || true
xset s noblank 2>/dev/null || true
if ! pgrep -f "/opt/pitunes/scripts/pitunes-kiosk-launch.sh" >/dev/null \
   && ! pgrep -x chromium >/dev/null \
   && ! pgrep -x chromium-browser >/dev/null; then
  /opt/pitunes/scripts/pitunes-kiosk-launch.sh &
fi
while true; do sleep 3600; done
EOF
chmod +x "/home/${KIOSK_USER}/.config/openbox/autostart"
chown -R "${KIOSK_USER}:${KIOSK_USER}" "/home/${KIOSK_USER}/.config"

mkdir -p /etc/lightdm/lightdm.conf.d /etc/lightdm/lightdm-gtk-greeter.conf.d
cat >/etc/lightdm/lightdm.conf.d/50-pitunes-kiosk.conf <<EOF
[Seat:*]
autologin-user=${KIOSK_USER}
autologin-user-timeout=0
autologin-session=openbox
user-session=openbox
greeter-hide-users=true
xserver-command=X -s 0 -dpms
EOF
cat >/etc/lightdm/lightdm-gtk-greeter.conf.d/pitunes-kiosk.conf <<'EOF'
[greeter]
background=#08080f
user-background=false
hide-user-image=true
EOF

# Precompile Python backend bytecode so first boot doesn't spend CPU compiling modules.
if [ -d /opt/pitunes/backend ] && command -v python3 >/dev/null 2>&1; then
  python3 -m compileall -q /opt/pitunes/backend 2>/dev/null || true
fi

# Defer non-display wireless/discovery daemons (Bluetooth UART/BlueALSA, AirPlay, mDNS)
# by 8 s so LightDM, Xorg, nginx, MPD, pitunes-api, and Chromium get full CPU & SD I/O at boot.
for unit in \
  hciuart.service \
  bluetooth.service \
  bluealsa.service \
  pitunes-bluetooth-discoverable.service \
  pitunes-bt-agent.service \
  pitunes-bluealsa-aplay.service \
  nqptp.service \
  shairport-sync.service \
  avahi-daemon.socket \
  avahi-daemon.service \
  systemd-timesyncd.service \
  pitunes-startup-scan.service; do
  systemctl disable "${unit}" 2>/dev/null || true
done
cat >/etc/systemd/system/pitunes-late-services.service <<'EOF'
[Unit]
Description=Start deferred PiTunes wireless and discovery services after UI boot
After=local-fs.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c 'for u in avahi-daemon.socket avahi-daemon.service hciuart.service bluetooth.service bluealsa.service pitunes-bt-agent.service pitunes-bluealsa-aplay.service pitunes-bluetooth-discoverable.service nqptp.service shairport-sync.service systemd-timesyncd.service pitunes-startup-scan.service; do systemctl cat "$u" >/dev/null 2>&1 && systemctl start --no-block "$u" || true; done'
EOF
cat >/etc/systemd/system/pitunes-late-services.timer <<'EOF'
[Unit]
Description=Defer non-display PiTunes background services until after UI startup

[Timer]
OnBootSec=8s
AccuracySec=1s
Unit=pitunes-late-services.service

[Install]
WantedBy=timers.target
EOF
systemctl enable pitunes-late-services.timer

systemctl enable lightdm
if systemctl cat pitunes-display.service >/dev/null 2>&1; then
  systemctl disable pitunes-display.service 2>/dev/null || true
fi
systemctl set-default graphical.target 2>/dev/null || true

echo "Kiosk enabled for user ${KIOSK_USER} (graphical target + PiTunes display service)."

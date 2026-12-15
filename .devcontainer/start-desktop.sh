#!/usr/bin/env bash
set -Eeuo pipefail

export DISPLAY="${DISPLAY:-:1}"
RESOLUTION="${VNC_RESOLUTION:-1280x800}"
VNC_DIR="${HOME}/.vnc"
PASS_FILE="${VNC_DIR}/passwd"
LOG_FILE="${VNC_DIR}/desktop.log"

mkdir -p "${VNC_DIR}"
chmod 700 "${VNC_DIR}"

# Create a per-Codespace password when the user has not supplied one.
# The VNC server itself enforces authentication; Codespaces port 6080 is
# also configured as private in devcontainer.json.
if [[ -n "${VNC_PASSWORD:-}" ]]; then
  printf '%s\n' "${VNC_PASSWORD}" | vncpasswd -f > "${PASS_FILE}"
else
  GENERATED_PASSWORD="$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 12 || true)"
  [[ -n "${GENERATED_PASSWORD}" ]] || GENERATED_PASSWORD="$(date +%s%N | sha256sum | cut -c1-12)"
  printf '%s\n' "${GENERATED_PASSWORD}" | vncpasswd -f > "${PASS_FILE}"
  echo
  echo "============================================================"
  echo "Temporary VNC password for this Codespace:"
  echo "${GENERATED_PASSWORD}"
  echo "Save it now. It will be regenerated if the Codespace is rebuilt."
  echo "============================================================"
  echo
fi
chmod 600 "${PASS_FILE}"

# Remove stale display state from an interrupted previous start.
vncserver -kill "${DISPLAY}" >/dev/null 2>&1 || true
rm -f "/tmp/.X${DISPLAY#:}-lock" "/tmp/.X11-unix/X${DISPLAY#:}"

cat > "${VNC_DIR}/xstartup" <<'XSTART'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec startxfce4
XSTART
chmod 700 "${VNC_DIR}/xstartup"

vncserver "${DISPLAY}" \
  -localhost yes \
  -geometry "${RESOLUTION}" \
  -depth 24 \
  -rfbauth "${PASS_FILE}" \
  -SecurityTypes VncAuth \
  -Log "*:stderr:100" >> "${LOG_FILE}" 2>&1

# noVNC's websockify bridges browser WebSockets to the local-only VNC server.
if pgrep -af 'websockify.*6080' >/dev/null; then
  pkill -f 'websockify.*6080' || true
fi
nohup websockify --web=/usr/share/novnc/ 6080 localhost:5901 \
  >> "${VNC_DIR}/websockify.log" 2>&1 &

sleep 2
if ! pgrep -af 'websockify.*6080' >/dev/null; then
  echo "ERROR: noVNC websockify did not start. See ${VNC_DIR}/websockify.log"
  exit 1
fi

echo "Linux desktop is ready on port 6080."
echo "Open the forwarded port and enter the VNC password above."

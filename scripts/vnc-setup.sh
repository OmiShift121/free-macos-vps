#!/usr/bin/env bash
# Enable the built-in macOS Screen Sharing/VNC server on a GitHub Actions runner
# and expose it through an ngrok TCP tunnel.
#
# Required env:
#   NGROK_AUTH_TOKEN   ngrok authtoken (https://dashboard.ngrok.com/auth)
# Optional env:
#   VNC_USER_PASSWORD  password for the new "vncuser" admin account (generated if unset)
#   VNC_PASSWORD       VNC-only password, max 8 chars (generated if unset)
set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:${PATH}"
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1

: "${NGROK_AUTH_TOKEN:?NGROK_AUTH_TOKEN is required}"

if [[ -z "${VNC_USER_PASSWORD:-}" ]]; then
  VNC_USER_PASSWORD="$(openssl rand -hex 12)"
fi
if [[ -z "${VNC_PASSWORD:-}" ]]; then
  VNC_PASSWORD="$(openssl rand -hex 4)"
fi
# Legacy VNC auth only uses the first 8 characters.
VNC_PASSWORD="${VNC_PASSWORD:0:8}"

# Mask only the ngrok token. The VNC passwords are printed below, so don't
# add-mask them or GitHub Actions will replace them with *** in the log.
echo "::add-mask::${NGROK_AUTH_TOKEN}"

# Speed up the runner a little.
sudo mdutil -i off -a >/dev/null 2>&1 || true

# Create a separate admin account. The runner account uses SecureToken, so its
# password cannot be reset non-interactively.
if ! sudo dscl . -read /Users/vncuser >/dev/null 2>&1; then
  sudo dscl . -create /Users/vncuser
  sudo dscl . -create /Users/vncuser UserShell /bin/bash
  sudo dscl . -create /Users/vncuser RealName "VNC User"
  sudo dscl . -create /Users/vncuser UniqueID 1001
  sudo dscl . -create /Users/vncuser PrimaryGroupID 80
  sudo dscl . -create /Users/vncuser NFSHomeDirectory /Users/vncuser
  sudo dscl . -passwd /Users/vncuser "$VNC_USER_PASSWORD"
  sudo createhomedir -c -u vncuser >/dev/null
fi

# Enable ARD/Screen Sharing and legacy VNC authentication.
KICKSTART="/System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart"
sudo "$KICKSTART" -configure -allowAccessFor -allUsers -privs -all
sudo "$KICKSTART" -configure -clientopts -setvnclegacy -vnclegacy yes

# Set the VNC-only password (XOR-obfuscated in com.apple.VNCSettings.txt).
printf '%s' "$VNC_PASSWORD" | perl -we 'BEGIN { @k = unpack "C*", pack "H*", "1734516E8BA8C5E2FF1C39567390ADCA" }; $_ = <>; chomp; s/^(.{8}).*/$1/; @p = unpack "C*", $_; foreach (@k) { printf "%02X", $_ ^ (shift @p || 0) }; print "\n"' | sudo tee /Library/Preferences/com.apple.VNCSettings.txt >/dev/null

sudo "$KICKSTART" -restart -agent -console
sudo "$KICKSTART" -activate

# Install and start ngrok.
brew install ngrok/ngrok/ngrok >/dev/null
ngrok config add-authtoken "$NGROK_AUTH_TOKEN" >/dev/null
ngrok tcp 5900 --log stdout >/tmp/ngrok.log 2>&1 &
NGROK_PID=$!

URL=""
for _ in $(seq 1 60); do
  URL="$(curl -fsS http://127.0.0.1:4040/api/tunnels 2>/dev/null | jq -r '.tunnels[0].public_url // empty' || true)"
  [[ -n "$URL" ]] && break
  sleep 1
done

if [[ -z "$URL" ]]; then
  echo "ngrok did not publish a tunnel. Log:"
  cat /tmp/ngrok.log || true
  kill "$NGROK_PID" 2>/dev/null || true
  exit 1
fi

# tcp://host:port -> vnc://host:port
VNC_URL="${URL/tcp:\/\//vnc://}"

{
  echo "## macOS desktop is ready"
  echo ""
  echo "- VNC address: \`${VNC_URL}\`"
  echo "- On a Mac: \`open ${VNC_URL}\`"
  echo "- Username: \`vncuser\`"
  echo "- System password: \`${VNC_USER_PASSWORD}\`"
  echo "- VNC-only password: \`${VNC_PASSWORD}\`"
  echo ""
  echo "Use the system password in Apple Screen Sharing / RealVNC. Cancel the workflow when done."
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"

# ngrok stays in the background; the workflow's sshx step keeps the job alive.
echo "ngrok PID: ${NGROK_PID}"
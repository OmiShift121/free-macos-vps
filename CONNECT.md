# Connecting to a free macOS machine

Every method here assumes you have a macOS runner or VM and permission to use it. For GitHub Actions, fork this repo and run the workflow from the **Actions** tab.

## 1. Web terminal via sshx (easiest)

Workflow: [`.github/workflows/macos-shell-sshx.yml`](.github/workflows/macos-shell-sshx.yml)

1. Actions → **macOS shell (sshx)** → **Run workflow**.
2. Pick `macos-15` or `macos-26` (Apple Silicon) or `macos-15-intel` / `macos-26-intel`.
3. Open the job log and find the `https://sshx.io/...` URL.
4. Open it in a browser. You get a full interactive shell, end-to-end encrypted, with no client install.

What runs on the runner:

```bash
curl -sSf https://sshx.io/get | sh -s run
```

- Works on macOS x86_64 and arm64.
- The URL is the key: anyone with it can join the terminal. On a public repo the log is public while the job runs.
- Closing the session ends the job; cancel the run if you want to stop early.

## 2. SSH via upterm

Workflow: [`.github/workflows/macos-shell-upterm.yml`](.github/workflows/macos-shell-upterm.yml)

1. Add your SSH public key to your GitHub account (Settings → SSH and GPG keys).
2. Actions → **macOS shell (upterm)** → **Run workflow**.
3. Keep `limit_access_to_actor` on (default) so only your GitHub account's keys can join.
4. Copy the `ssh ...@uptermd.upterm.dev` command from the job log or job summary and run it locally.
5. Type `exit` or press Ctrl-D to end the session and let the workflow finish. `~.` only disconnects you; the session keeps waiting.

Useful options:

- `full_access: true` — allows VS Code Remote-SSH, `scp`, `sftp`, and port forwarding. Requires `limit_access_to_actor: true` or `limit_access_to_users`.
- `limit_access_to_users: "alice,bob"` — restrict to specific GitHub users.
- `wait_timeout_minutes: 10` — if nobody connects in 10 minutes, end the session.

Inside the session, `touch $GITHUB_WORKSPACE/continue` resumes the workflow without ending the SSH session.

## 3. GUI over VNC

Workflow: [`.github/workflows/macos-vnc.yml`](.github/workflows/macos-vnc.yml) · Script: [`scripts/vnc-setup.sh`](scripts/vnc-setup.sh)

GitHub-hosted macOS runners are headless by default, but the macOS GUI stack is installed. The workflow enables the built-in Screen Sharing/ARD server, creates a `vncuser` admin account, and tunnels TCP 5900 with ngrok.

1. Create a free ngrok account and copy the authtoken from <https://dashboard.ngrok.com/auth>.
2. Add repository secrets:
   - `NGROK_AUTH_TOKEN` — required.
   - `VNC_USER_PASSWORD` — optional; generated if unset.
   - `VNC_PASSWORD` — optional; generated if unset (8 characters max, VNC legacy limit).
3. Actions → **macOS desktop (VNC)** → **Run workflow**.
4. Open the log and copy the `open vnc://<host>:<port>` line and the credentials.
5. On a Mac, run `open vnc://<host>:<port>` and log in with `vncuser` + `VNC_USER_PASSWORD`. On Windows/Linux use RealVNC Viewer or TigerVNC with the same host/port and credentials.

Notes:

- Apple Screen Sharing and RealVNC ask for the **system** username/password (`vncuser` / `VNC_USER_PASSWORD`), not the VNC-only password.
- VNC on a GitHub runner is slow (no GPU acceleration). Use it for clicking through System Settings, Xcode UI, or Safari testing, not video.
- The workflow also starts sshx so you keep a shell for debugging. Remove that step if you only want VNC.
- ngrok's free tier gives random TCP endpoints; the URL changes every run.
- If you set `VNC_USER_PASSWORD` / `VNC_PASSWORD` as repo secrets, GitHub masks them in logs (they show as `***`); use the values you set. If unset, random values are generated and printed in the log/summary. `VNC_PASSWORD` is truncated to 8 characters because legacy VNC auth only uses 8.

## 4. Provider-native access

| Provider | How to connect |
| --- | --- |
| **GetMac** | Enable **Settings → Remote access** first. SSH: `ssh <virtual-machine-id>@ssh.getmac.io` (add your key under SSH Keys). Browser: **Remote Display** (GUI) or **Terminal**. Port forwarding works except VNC port 5900. Login for macOS prompts: `admin` / `admin`. On paid plans, self-created instances self-delete 60 minutes after creation. |
| **Macswarm** | Run the installer at `app.macswarm.com/install`; it registers a key and adds `Host macswarm` to your SSH config. Then `ssh macswarm`. No VNC. |
| **MacinCloud** | Browser remote desktop, RDP, or VNC from the MacinCloud dashboard. |
| **Bitrise** | Open the build → **Remote access** → SSH or VNC (macOS only). |
| **Codemagic** | Enable SSH access on the build machine; the build log prints the `ssh` command and password. |
| **CircleCI** | Rerun a job with SSH from the web app or `circleci` CLI; Free plan sessions last 1 hour. |
| **MacStadium / AWS EC2 Mac** | SSH (Remote Login) or Apple Screen Sharing (`vnc://host`) after enabling Remote Management. |
| **Figment / NoMac** | Remote desktop, SSH, or browser console from the provider dashboard. |

## 5. Tunnels and relays compared

| Tool | Protocol | Account needed? | Works on macOS runner? | Notes |
| --- | --- | --- | --- | --- |
| **sshx** | Web terminal (HTTPS) | No | Yes, arm64 + x86_64 | E2E encrypted; URL is the key; collaborative canvas |
| **upterm** | SSH via `uptermd.upterm.dev` | No | Yes | `action-upterm@v2`; key allowlists; VS Code Remote-SSH with `full-access` |
| **tmate** | SSH + web terminal | Self-hosted server now | Yes, but not with default hosted server | Public `ssh.tmate.io` down since July 2025 |
| **ngrok** | TCP/HTTP | Free account + authtoken | Yes | Used for VNC (TCP 5900); random URL on free tier |
| **Cloudflare Tunnel** | HTTP/TCP via `cloudflared` | Cloudflare account + domain for named tunnels | Yes | Quick tunnels are HTTP; named tunnels can expose SSH/VNC |
| **Tailscale** | WireGuard mesh / Tailscale SSH | Tailscale account + auth key | Yes | Best for persistent private access; needs auth key secret |
| **bore** | TCP via `bore.pub` | No | Yes | Free public TCP relay; simple VNC/SSH tunnel |
| **localhost.run / serveo** | SSH reverse tunnel | No | Yes | Free, ephemeral; mostly HTTP, check TCP support |

## 6. Security checklist

- Treat sshx/upterm/ngrok URLs and VNC passwords as secrets. Public repo logs are public.
- Prefer a **private repo** for interactive sessions, or `limit-access-to-actor: true` with upterm.
- Cancel the workflow when you are done; don't leave a runner open for hours.
- Don't put long-lived credentials on a CI runner. Use repository secrets and assume the runner is wiped.
- Rotate `NGROK_AUTH_TOKEN` if it leaks; it is tied to your ngrok account.
- For VNC, change the generated passwords or set your own secrets; the legacy VNC password is limited to 8 characters.
- GitHub Actions hosted runners are ephemeral; anything you save outside the workspace or an artifact is gone when the job ends.
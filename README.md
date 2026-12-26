# free-macos-vps

Free macOS VPS / cloud Mac options, with working GitHub Actions workflows for SSH, web terminal, and VNC access.

**Checked December 26, 2026.** Prices and free tiers change often — see [SEARCH.md](SEARCH.md) for live search links and [PROVIDERS.md](PROVIDERS.md) for the full source list.

> **The short answer:** there is no permanent, always-on, free macOS VPS. macOS only runs on Apple hardware, and Apple's license allows at most two macOS VMs per Mac. What you can actually get for $0 is one of:
>
> - **Free CI runners** — GitHub Actions on a public repo is the only unmetered option (6-hour job cap, 5 concurrent macOS jobs).
> - **Monthly free tiers** — GetMac (100 min), Codemagic (250 min), Bitrise (500 min shared), CircleCI (~150 macOS min), AppVeyor (public projects), Azure Pipelines (1,800 min with a linked Azure subscription).
> - **One-shot trials** — Macswarm (1 Pod-hour), MacinCloud ($0.99 for 24 hours).
> - **A local VM** — free if you already own a Mac (UTM, Tart, VirtualBuddy).

## Quick start: get a macOS shell in ~2 minutes

Fork or clone this repo, then open **Actions** and run one of the `workflow_dispatch` workflows:

| Workflow | What you get | Connect with |
| --- | --- | --- |
| [`macos-shell-sshx.yml`](.github/workflows/macos-shell-sshx.yml) | Interactive shell + web terminal on a macOS runner | The `https://sshx.io/...` link printed in the job log |
| [`macos-shell-upterm.yml`](.github/workflows/macos-shell-upterm.yml) | Interactive shell over SSH (no web UI) | The `ssh ...@uptermd.upterm.dev` command printed in the job log / job summary |
| [`macos-vnc.yml`](.github/workflows/macos-vnc.yml) | Full macOS desktop over VNC (Screen Sharing) | `open vnc://<host>:<port>` printed in the log |
| [`macos-run.yml`](.github/workflows/macos-run.yml) | Run a one-off command and get the output | The job log |

From the CLI:

```bash
gh workflow run macos-shell-sshx.yml -f runner=macos-15 -f timeout_minutes=60
gh run watch
```

Pick `macos-15` or `macos-26` for Apple Silicon (M1, 3 vCPU, 7 GB RAM), or `macos-15-intel` / `macos-26-intel` for Intel (4 vCPU, 14 GB RAM). `macos-latest` currently resolves to `macos-26` (arm64).

**Security note:** job logs on a public repo are visible to anyone. The sshx/upterm/ngrok URLs are printed there, so treat them as passwords, cancel the run when you are done, and prefer a private repo or `limit-access-to-actor: true` for anything sensitive. The VNC workflow needs repo secrets `NGROK_AUTH_TOKEN`, `VNC_USER_PASSWORD`, and `VNC_PASSWORD` (see [CONNECT.md](CONNECT.md#3-gui-over-vnc)).

## Free options compared

| Option | What is free | Hardware | Interactive access | Card? | Main catch |
| --- | --- | --- | --- | --- | --- |
| **GitHub Actions — public repo** | Unlimited standard runners; 6 h/job; 5 concurrent macOS jobs | Apple M1, 3 vCPU, 7 GB, 14 GB SSD **or** Intel, 4 vCPU, 14 GB, 14 GB SSD | SSH (upterm), web terminal (sshx), VNC (ngrok) | No | Must be used for the repo's software project; public logs; runner wiped after job |
| **GitHub Actions — private repo** | $12/month included compute ≈ 193 macOS min at $0.062/min | Same as above | Same as above | No | macOS minutes burn ~10× faster than Linux |
| **GetMac Free** | 100 compute min/month, 1 VM, up to 3 projects | Apple Silicon M4 | SSH, browser Remote Display, browser Terminal (while a job runs) | No | Free plan is CI runners only; self-created VMs need a paid plan; minutes shared across free projects |
| **GetMac Open Source** | 2,000 min/month, 2 VMs, 12 months, by application | Apple Silicon M4 | Same as above | No | Public repo, OSI license, active project, GetMac badge in README |
| **Macswarm Free** | 1 Pod-hour once (60 min) | Apple Silicon Mac mini (EU) | SSH via `ssh.macswarm.com`; no VNC | No | One-time; no root; no GUI; Pod destroyed 10 min after last session |
| **Codemagic Free** | 250 macOS M2 min/month, 1 parallel build, 120 min max | Mac mini M2 | SSH to the build machine | No | CI-first; minutes refill monthly |
| **Bitrise Hobby** | 500 min/month shared Linux/macOS, 1 private app, unlimited public apps | M2 Pro Medium, 4 CPU, 6 GB | Remote access via SSH or VNC (macOS) | Card verification | 90 min build timeout on Hobby |
| **CircleCI Free** | 30,000 credits/month; macOS M4 Pro Medium is 200 credits/min ≈ 150 min | M4 Pro Medium | Rerun job with SSH (1 hour on Free) | No | Credits shared with Linux/Windows jobs |
| **AppVeyor** | Free for public/open-source projects, unlimited public projects | macOS build VMs | CI build VMs | No | 60 min max job |
| **Azure Pipelines** | 1,800 min/month on 1 Microsoft-hosted parallel job (macOS available) | macOS hosted agents | CI only | Linked Azure subscription | 60 min per run; public-project free tier retired for new projects |
| **Xcode Cloud** | 25 compute hours/month with Apple Developer Program ($99/year) | Apple Silicon | CI only, no shell | Apple Developer Program | Xcode projects only |
| **MacinCloud trial** | $0.99 for 24 hours (first-time customers, managed plan) | Managed Mac | Full remote desktop | Yes ($0.99) | Trial only; then from $25/month or $1/hour PAYG |
| **MacStadium** | No free trial | Dedicated Mac mini/Studio | SSH, VNC/Screen Sharing | Paid | From ~$109/month |
| **AWS EC2 Mac** | Not free | Dedicated Mac host, M1–M4 | SSH, Screen Sharing | Paid | 24-hour minimum; ~$1.23/hour for mac-m4 |
| **Figment** | No free tier | Intel or Apple Silicon VM | Remote desktop, SSH, browser | Paid | $0.15/hour Intel, $0.40/hour Apple Silicon; $25 minimum credit |
| **NoMac** | No free tier | Apple Silicon VM | SSH / remote desktop | Paid | From $1.20/hour |
| **Local VM on your own Mac** | Free software | Your Mac | Screen Sharing / VM window | You own a Mac | UTM, Tart, VirtualBuddy; Apple license caps at 2 VMs per Mac |

## Desktop environment: what actually has a GUI?

| Option | Desktop? | How to use it |
| --- | --- | --- |
| GitHub Actions macOS runner | **Not by default** — headless shell only | Run [`macos-vnc.yml`](.github/workflows/macos-vnc.yml) to enable the built-in Screen Sharing/VNC server and tunnel it with ngrok. Full Aqua desktop, slow but usable. |
| GetMac | **Yes** (paid plan for self-created VMs; on Free, Remote Display works while a CI job runs) | Dashboard → **Remote Display**, or SSH for terminal only |
| Macswarm | No | SSH only (`ssh macswarm`), no VNC or screen sharing |
| MacinCloud | **Yes** | Browser remote desktop / RDP / VNC |
| MacStadium / AWS EC2 Mac | **Yes** | Screen Sharing (VNC) or SSH |
| Figment / NoMac | **Yes** | Remote desktop, SSH, browser |
| Bitrise (macOS) | **Yes** | Remote access via SSH or VNC from the build page |
| Codemagic / CircleCI / AppVeyor / Azure / Xcode Cloud | No | SSH (Codemagic, CircleCI) or CI logs only |

## Best free options in detail

### 1. GitHub Actions macOS runners — best overall free option

Standard GitHub-hosted macOS runners are **free and unmetered on public repositories**. On private repos, GitHub Free includes $12/month of compute; at $0.062/minute that is about **193 macOS minutes/month**.

- **Apple Silicon (`macos-15`, `macos-26`, `macos-latest`)**: 3 vCPU M1, 7 GB RAM, 14 GB SSD.
- **Intel (`macos-15-intel`, `macos-26-intel`)**: 4 vCPU, 14 GB RAM, 14 GB SSD. Intel runners are slated for retirement in fall 2027.
- **Limits**: 6-hour job cap, 5 concurrent macOS jobs on Free/Pro/Team, 50 on Enterprise.
- **Catch**: GitHub's terms tie hosted-runner use to the software project in the repo. Don't use it as a permanent personal server; use it for builds, tests, debugging, and short interactive sessions.
- **Runner images**: macOS 13 was removed June 8, 2026; macOS 14 retired November 2, 2026; macOS 15 deprecation starts August 2, 2027.

The workflows in this repo give you a shell (`sshx` or `upterm`), a desktop (`VNC`), or a one-off command runner.

### 2. GetMac — free monthly macOS CI with remote access

- **Free**: 100 compute minutes/month, 1 VM at a time, up to 3 projects, **no credit card**.
- **Open Source Plan**: 2,000 minutes/month and 2 VMs for qualifying public OSS repos (OSI license, active, GetMac badge in README, 12-month grant).
- **Hardware**: Apple Silicon M4.
- **Access**: SSH (`ssh <vm-id>@ssh.getmac.io`), browser **Remote Display** (full desktop), browser **Terminal**. Remote access is off by default; enable it under **Settings → Remote access**.
- **Catch**: On the Free plan, runners are created by CI jobs (GitHub Actions, GitLab, Buildkite); creating standalone VMs needs a paid plan. Free minutes are shared across all your Free projects on the same GitHub account.
- **Paid**: Developer $11.99/month for 1,000 minutes.

### 3. Macswarm — free one-hour Apple Silicon VM

- **Free**: 1 Pod-hour once (60 minutes), no credit card. The first 15 minutes of agent setup are not metered.
- **Hardware**: Apple Silicon Mac mini in the EU (Netherlands), with Xcode and pre-booted iOS Simulators.
- **Access**: SSH via `ssh.macswarm.com` after running the installer at `app.macswarm.com/install`; keyed ED25519 only. No VNC/screen sharing, no root.
- **Catch**: One-time free hour; Pod is destroyed 10 minutes after the last session; paid packs from $15 for 15 Pod-hours.

### 4. Codemagic, Bitrise, CircleCI, AppVeyor, Azure Pipelines

- **Codemagic Free**: 250 macOS M2 minutes/month, 1 parallel build, 120-minute build cap. SSH access to the build machine is available for debugging.
- **Bitrise Hobby**: 500 build minutes/month shared between Linux and macOS, 1 private app, unlimited public apps, card verification required. Remote access via SSH or VNC (macOS) from the build page. 90-minute build timeout.
- **CircleCI Free**: 30,000 credits/month; macOS M4 Pro Medium costs 200 credits/minute, so about **150 macOS minutes/month**. "Rerun job with SSH" gives a 1-hour SSH session on Free.
- **AppVeyor**: Free for public/open-source projects, unlimited public projects, macOS build VMs, 60-minute max job.
- **Azure Pipelines**: 1,800 free minutes/month on one Microsoft-hosted parallel job, 60 minutes per run; macOS agents are available. Requires a linked Azure subscription. New public-project free grants were retired; existing ones go private in 2027.
- **Xcode Cloud**: 25 compute hours/month included with an Apple Developer Program membership ($99/year). CI only, no shell.

### 5. Near-free trials and full-desktop options

- **MacinCloud**: $0.99 24-hour trial for first-time customers on the Managed Server plan. Full remote desktop. After the trial: from $25/month or $1/hour pay-as-you-go.
- **MacStadium**: no free trial on individual Macs; dedicated Mac mini/Studio from about $109/month. Full SSH/VNC.
- **AWS EC2 Mac**: dedicated Mac hosts, 24-hour minimum, about $1.23/hour for mac-m4. Not free, but the closest thing to a real "macOS VPS" with full admin and desktop.
- **Figment**: Intel VM $0.15/hour or $2/day; Apple Silicon VM $0.40/hour or $6/day; $25 minimum first credit purchase. Remote desktop, SSH, browser, admin access.
- **NoMac**: Apple Silicon VM from $1.20/hour, billed per minute. SSH/remote desktop.
- **HostMyApple**: macOS cloud servers from $24.99/month.
- **Scaleway Mac mini**: M4 from €0.22/hour or €149/month.

### 6. Free local VMs (if you already own a Mac)

- **UTM** — free, open-source, App Store or direct download; runs macOS, Linux, Windows on Apple Silicon and Intel.
- **Tart** — free, open-source; Apple Silicon only; used by Cirrus Labs for CI.
- **VirtualBuddy** — free, open-source; Apple Silicon; designed for macOS VMs.
- **Docker-OSX / OSX-KVM** — free but hacky; runs macOS on Linux/QEMU. Check Apple's license before relying on it.

## What changed in 2025–2026 (don't follow old tutorials)

- **Cirrus CI shut down June 1, 2026.** Cirrus Runners closed to new customers. Old "free macOS CI via Cirrus" guides are dead.
- **tmate's public servers (`ssh.tmate.io`) shut down in July 2025.** `mxschmitt/action-tmate@v3` no longer works with default settings; use `sshx`, `action-upterm@v2`, or self-host `tmate-ssh-server`. The hosted service is still tracked in [tmate-io/tmate#336](https://github.com/tmate-io/tmate/issues/336).
- **Travis CI ended macOS support on March 31, 2025.**
- **GitHub Actions pricing changed January 1, 2026:** hosted runner prices dropped, but the Free plan's included compute is now $12/month (≈193 macOS minutes) instead of 2,000 minutes. Public repos remain free.
- **macOS 13 runners removed June 8, 2026; macOS 14 retired November 2, 2026.** Use `macos-15` or `macos-26`.
- **GitHub-hosted macOS capacity is tight.** Jobs can queue or fail with "runner not acquired"; retry or switch between `macos-15` and `macos-26`.

## Troubleshooting

- **"The job was not started because your account is locked due to a billing issue."** GitHub blocks Actions on the whole account until the billing issue is resolved, even for public repos. Check **Settings → Billing** (a failed payment method or an expired card can lock Actions).
- **"The job was not acquired by Runner of type hosted" / long queue on macOS.** GitHub's macOS capacity is tight. Retry, or switch between `macos-15` and `macos-26` (or the `-intel` labels).
- **VNC workflow fails with `NGROK_AUTH_TOKEN is required`.** Add the `NGROK_AUTH_TOKEN` repository secret.
- **upterm session starts but nobody can connect.** Add an SSH key to your GitHub account, or set `limit_access_to_actor: false` (anyone with the session ID can then join).
- **sshx URL never appears.** Check the job log for the install script error; the runner needs outbound HTTPS to `sshx.io`.

## Ways to connect

See [CONNECT.md](CONNECT.md) for copy-paste commands and workflow details. Quick summary:

- **Web terminal**: `sshx` — one command, prints a URL, works on macOS arm64/x86_64, end-to-end encrypted.
- **SSH over relay**: `upterm` / `owenthereal/action-upterm@v2` — prints an `ssh` command, supports `limit-access-to-actor` and VS Code Remote-SSH.
- **GUI desktop**: enable macOS Screen Sharing/ARD, tunnel TCP 5900 with ngrok, open `vnc://host:port` in Apple Screen Sharing or RealVNC.
- **Provider-native**: GetMac SSH/Remote Display, Macswarm `ssh macswarm`, Bitrise remote access, CircleCI SSH rerun, MacinCloud browser desktop.
- **Tunnels without an account**: `sshx`, `upterm`, `bore.pub`; with an account: ngrok, Cloudflare Tunnel, Tailscale.

## Search online

See [SEARCH.md](SEARCH.md) for live search queries, GitHub searches, Reddit/HN searches, and provider pricing pages to re-check. Free tiers in this space change every few months; the file includes a checklist for verifying whether a "free macOS VPS" is real.

## Repo layout

```text
.
├── README.md
├── PROVIDERS.md                  # full provider table + sources
├── CONNECT.md                    # SSH, web terminal, VNC, provider-native access
├── SEARCH.md                     # live search queries and links
├── scripts/
│   └── vnc-setup.sh              # enables macOS Screen Sharing + ngrok tunnel
└── .github/workflows/
    ├── macos-shell-sshx.yml      # web terminal via sshx
    ├── macos-shell-upterm.yml    # SSH via upterm
    ├── macos-vnc.yml             # full desktop via VNC + ngrok
    └── macos-run.yml             # run a one-off command
```

## Sources

- GitHub Actions runner pricing: <https://docs.github.com/en/billing/reference/actions-runner-pricing>
- GitHub Actions billing / included compute: <https://docs.github.com/en/billing/concepts/product-billing/github-actions>
- GitHub-hosted runner specs: <https://docs.github.com/en/actions/reference/runners/github-hosted-runners>
- GitHub Actions limits: <https://docs.github.com/en/actions/reference/limits>
- GetMac pricing and docs: <https://getmac.io/pricing>, <https://getmac.io/docs/billing/free-plan>, <https://getmac.io/docs/instances/remote-access>
- Macswarm pricing: <https://macswarm.com/pricing/>
- Codemagic pricing: <https://codemagic.io/pricing/>
- Bitrise pricing: <https://bitrise.io/pricing>
- CircleCI pricing: <https://circleci.com/pricing/>
- AppVeyor pricing: <https://www.appveyor.com/pricing/>
- Azure Pipelines pricing: <https://azure.microsoft.com/en-us/pricing/details/devops/azure-devops-services/>
- Xcode Cloud: <https://developer.apple.com/xcode-cloud/>
- MacinCloud trial: <https://support.macincloud.com/support/solutions/articles/8000061773-is-there-a-trial-for-macincloud->
- MacStadium pricing: <https://macstadium.com/pricing>
- AWS EC2 Mac: <https://aws.amazon.com/ec2/instance-types/mac/>
- Figment Mac hosting: <https://figment.so/mac-hosting>
- sshx: <https://github.com/ekzhang/sshx>
- upterm / action-upterm: <https://github.com/owenthereal/upterm>, <https://github.com/owenthereal/action-upterm>
- tmate hosted shutdown: <https://github.com/tmate-io/tmate/issues/336>
- VNC-on-Actions prior art: <https://github.com/dikeckaan/MacOS-Workflow-VNC>

## License

MIT — see [LICENSE](LICENSE).
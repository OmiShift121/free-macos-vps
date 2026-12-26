# Providers

Full list of options checked on **December 26, 2026**. Free tiers change often; re-check the source links before relying on a number.

## Truly free (no card or one-time trial)

| Provider | Free allowance | Hardware | Access | Card | Notes | Source |
| --- | --- | --- | --- | --- | --- | --- |
| GitHub Actions (public repo) | Unlimited standard runners; 6 h/job; 5 concurrent macOS jobs | M1 3 vCPU/7 GB or Intel 4 vCPU/14 GB | SSH (upterm), web terminal (sshx), VNC (ngrok) | No | Must be used for the repo's software project | [Docs](https://docs.github.com/en/billing/concepts/product-billing/github-actions) |
| GetMac Free | 100 compute min/month; 1 VM; 3 projects | Apple Silicon M4 | SSH, Remote Display, Terminal while a job runs | No | Free plan is CI runners only; self-created VMs need paid plan | [Free plan](https://getmac.io/docs/billing/free-plan) |
| Macswarm Free | 1 Pod-hour once (60 min) | Apple Silicon Mac mini (EU) | SSH via `ssh.macswarm.com`; no VNC | No | No root; Pod destroyed 10 min after last session | [Pricing](https://macswarm.com/pricing/) |
| Codemagic Free | 250 macOS M2 min/month; 1 parallel build | Mac mini M2 | SSH to build machine | No | 120 min max build | [Pricing](https://codemagic.io/pricing/) |
| CircleCI Free | 30,000 credits/month; macOS M4 Pro Medium 200 credits/min ≈ 150 min | M4 Pro Medium | Rerun job with SSH (1 h on Free) | No | Credits shared with other jobs | [Pricing](https://circleci.com/pricing/) |
| AppVeyor | Free for public/open-source projects | macOS build VMs | CI build VMs | No | 60 min max job | [Pricing](https://www.appveyor.com/pricing/) |
| Bitrise Hobby | 500 min/month shared Linux/macOS; 1 private app; unlimited public apps | M2 Pro Medium 4 CPU/6 GB | SSH or VNC remote access (macOS) | Card verification | 90 min build timeout | [Pricing](https://bitrise.io/pricing) |
| Azure Pipelines | 1,800 min/month on 1 Microsoft-hosted parallel job | macOS hosted agents | CI only | Linked Azure subscription | 60 min per run; public-project free tier retired for new projects | [Pricing](https://azure.microsoft.com/en-us/pricing/details/devops/azure-devops-services/) |
| GetMac Open Source | 2,000 min/month; 2 VMs; 12 months | Apple Silicon M4 | SSH, Remote Display, Terminal | No | Public repo, OSI license, active, GetMac badge in README | [Open Source Plan](https://getmac.io/docs/billing/open-source-plan) |

## Trial or membership

| Provider | Offer | Hardware | Access | Notes | Source |
| --- | --- | --- | --- | --- | --- |
| MacinCloud | $0.99 for 24 hours (first-time customers, Managed Server) | Managed Mac | Full remote desktop | Then from $25/month or $1/hour PAYG | [Trial FAQ](https://support.macincloud.com/support/solutions/articles/8000061773-is-there-a-trial-for-macincloud-) |
| Xcode Cloud | 25 compute hours/month | Apple Silicon | CI only, no shell | Included with Apple Developer Program ($99/year) | [Xcode Cloud](https://developer.apple.com/xcode-cloud/) |
| Bitrise 30-day trial | 500 builds during trial | Pro machines | SSH/VNC | Then Hobby or paid | [Pricing](https://bitrise.io/pricing) |
| GetMac paid | 1,000 min/month for $11.99 | Apple Silicon M4 | SSH, Remote Display, Terminal, standalone VMs | Developer plan; Team $33.99 for 3,000 min | [Pricing](https://getmac.io/pricing) |

## Paid (not free, but real macOS VPS / desktop)

| Provider | Price | Hardware | Access | Notes | Source |
| --- | --- | --- | --- | --- | --- |
| MacStadium | From ~$109/month | Dedicated Mac mini/Studio | SSH, VNC/Screen Sharing | No free trial on individual Macs | [Pricing](https://macstadium.com/pricing) |
| AWS EC2 Mac | ~$1.23/hour (mac-m4) | Dedicated Mac host, M1–M4 | SSH, Screen Sharing | 24-hour minimum; billed while stopped | [EC2 Mac](https://aws.amazon.com/ec2/instance-types/mac/) |
| Figment | Intel $0.15/h or $2/day; Apple Silicon $0.40/h or $6/day | Intel or Apple Silicon VM | Remote desktop, SSH, browser, admin | $25 minimum first credit purchase | [Mac hosting](https://figment.so/mac-hosting) |
| NoMac | From $1.20/hour, billed per minute | Apple Silicon VM | SSH / remote desktop | From $20 minimum | [NoMac](https://nomac.app/) |
| HostMyApple | From $24.99/month | Mac VPS | Remote desktop / SSH | — | [HostMyApple](https://www.hostmyapple.com/) |
| Scaleway Mac mini | From €0.22/hour or €149/month | Mac mini M4 | SSH / VNC | — | [Scaleway](https://www.scaleway.com/en/mac-mini/) |
| Macswarm packs | $15 for 15 Pod-hours; $0.80–$1.00/Pod-hour | Apple Silicon Mac mini (EU) | SSH only | No root, no GUI | [Pricing](https://macswarm.com/pricing/) |

## Local VMs (free software, needs your own Mac)

| Tool | Platforms | Notes |
| --- | --- | --- |
| [UTM](https://getutm.app/) | Apple Silicon + Intel | Free, open source, App Store or direct download |
| [Tart](https://github.com/cirruslabs/tart) | Apple Silicon | Free, open source; used for CI |
| [VirtualBuddy](https://github.com/insidegui/VirtualBuddy) | Apple Silicon | Free, open source; macOS VMs |
| [Docker-OSX](https://github.com/sickcodes/Docker-OSX) | Linux/macOS host | QEMU-based; hacky; check Apple license |

## Licensing and verification notes

- **Apple's license**: macOS may be virtualized only on Apple-branded hardware, and at most two macOS VMs may run on one Mac at a time. Any provider claiming macOS on non-Apple hardware is either violating the license or using a hackintosh setup.
- **"Free" usually means CI**: GitHub Actions, GetMac Free, Codemagic, Bitrise, CircleCI, AppVeyor, and Azure Pipelines are build runners. They are wiped or stopped when the job ends; they are not persistent servers.
- **Check before signing up**: Does it need a card? Is the free allowance monthly or one-time? Is SSH/VNC included or paid? Is the VM destroyed after the job? Is there a build timeout? Is there an idle timeout? Are egress/bandwidth costs extra?
- **Watch for old tutorials**: Cirrus CI shut down June 1, 2026; tmate's public servers shut down July 2025; Travis CI ended macOS support March 31, 2025.
# Sunlight Linux

**A UEFI-only Linux distribution based on Void Linux, built around its own
init system.** [slinit](https://github.com/sunlightlinux/slinit) runs as
PID 1, sessions are registered by [slinit-logind](https://github.com/sunlightlinux/slinit)
through [slpam](https://github.com/sunlightlinux/slpam) instead of elogind,
the base system is installed by [slinstaller](https://github.com/sunlightlinux/slinstaller)
from packages built in [slpkgs](https://github.com/sunlightlinux/slpkgs),
and the live ISOs it starts from are built by [sldist](https://github.com/sunlightlinux/sldist).

## Projects

| Project | What it is | Language | Release |
|---|---|---|---|
| [**slinit**](https://github.com/sunlightlinux/slinit) | Init system and service manager: PID 1, user mode or container; dinit-compatible, with features from runit, s6, OpenRC, upstart, finit, launchd, immortal, sysvinit and systemd's service manager | Go | ![release](https://img.shields.io/github/v/tag/sunlightlinux/slinit?sort=semver&label=) |
| [**slpam**](https://github.com/sunlightlinux/slpam) | `pam_slinit.so`: registers logins with slinit-logind, so a system logs users in without `pam_elogind.so` | C | ![release](https://img.shields.io/github/v/tag/sunlightlinux/slpam?sort=semver&label=) |
| [**slinstaller**](https://github.com/sunlightlinux/slinstaller) | System installer: partitions (GPT, LUKS, LVM, RAID), installs the base with xbps, sets up GRUB and a first boot under slinit | Go | ![release](https://img.shields.io/github/v/tag/sunlightlinux/slinstaller?sort=semver&label=) |
| [**slkernel**](https://github.com/sunlightlinux/slkernel) | The kernel: AOSP's `android-mainline` branches plus a small, listed set of Sunlight patches, released as tags | — | [tags](https://github.com/sunlightlinux/slkernel/tags) |
| [**slpkgs**](https://github.com/sunlightlinux/slpkgs) | Package collection: an `xbps-src` fork of void-packages, with the Sunlight delta on `next` | shell | — |
| [**slxbps**](https://github.com/sunlightlinux/slxbps) | The XBPS package manager ported to Go, as a drop-in replacement for the C tools, plus `slxbps`, a front end with history and undo; not yet used on real systems, so the distribution still installs with the C xbps | Go | ![release](https://img.shields.io/github/v/tag/sunlightlinux/slxbps?sort=semver&label=) |
| [**sldist**](https://github.com/sunlightlinux/sldist) | Image builder: live ISOs, container images and WSL distributions, built from YAML definitions with everything taken from xbps packages | Go | — |
| [**sldocs**](https://github.com/sunlightlinux/sldocs) | Requirements, specs, plans, the known-good configuration, and findings: bugs, fixes and what hid them | Markdown | — |
| [**.github**](https://github.com/sunlightlinux/.github) | The organization-wide files: this profile, and the community files (code of conduct, contributing guide, security policy, issue and pull-request templates) a repository uses when it has none of its own | Markdown | — |
| [**slmanifests**](https://github.com/sunlightlinux/slmanifests) | The `repo` manifest that checks all of the above out into one tree | XML | — |
| [**ci**](https://github.com/sunlightlinux/ci) | Continuous integration: the Jenkins pipeline that builds packages with `xbps-src` on Sunlight build machines, and `slpkgs-build`, the script it runs there | shell | — |

Not sure which one you need? The organization's
[contributing guide](https://github.com/sunlightlinux/.github/blob/main/CONTRIBUTING.md#finding-the-right-repository)
maps each part of the system (a service, a login, a package, the kernel) to
its repository.

## Get the source

```bash
repo init -u https://github.com/sunlightlinux/slmanifests.git -b main
repo sync -j4
```

[slmanifests](https://github.com/sunlightlinux/slmanifests#projects) shows
where each project lands in the tree; each project's README says how to
build, test and contribute to it.

## Direction

Sunlight is being built towards two targets, both on x86_64:

- **Professional audio/video**: a low-latency workstation for JACK and
  PipeWire, on Sunlight's own full-preemption kernel and an init system
  that sets real-time scheduling per service.
- **Enterprise server**: a release supported for three years, on a frozen
  package set, slinit's long-term-support line and a long-term kernel
  line, which slkernel does not have yet: it follows a rolling upstream.

Neither is delivered yet. The [plan](https://github.com/sunlightlinux/sldocs/blob/main/plans/distribution-pro-audio-video-and-enterprise-server.md)
records what exists towards each, what is missing, and the order of work.

## Status

Under active development. Each project states its own maturity on its
front page, and [sldocs](https://github.com/sunlightlinux/sldocs) records
what is met, what is planned and what is not true yet.

All Sunlight code is licensed under Apache 2.0, except the kernel (GPL-2.0)
and the parts imported from upstreams, which keep their own licences.

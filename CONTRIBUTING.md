# Contributing to Sunlight Linux

Thank you for your interest in contributing to Sunlight Linux.

This is the organization's default guide. **Each project has its own
CONTRIBUTING.md, and that file governs**: build and test commands, commit
format and review expectations differ between a PAM module, a kernel tree
and a documentation repository.

| Project | Its guide |
|---|---|
| slinit | [CONTRIBUTING.md](https://github.com/sunlightlinux/slinit/blob/main/CONTRIBUTING.md) |
| slpam | [CONTRIBUTING.md](https://github.com/sunlightlinux/slpam/blob/main/CONTRIBUTING.md) |
| slinstaller | [CONTRIBUTING.md](https://github.com/sunlightlinux/slinstaller/blob/main/CONTRIBUTING.md) |
| slkernel | [CONTRIBUTING.md](https://github.com/sunlightlinux/slkernel/blob/main/CONTRIBUTING.md) |
| slpkgs | [CONTRIBUTING.md](https://github.com/sunlightlinux/slpkgs/blob/main/CONTRIBUTING.md) |
| sldocs | [CONTRIBUTING.md](https://github.com/sunlightlinux/sldocs/blob/main/CONTRIBUTING.md) |
| slxbps | [CONTRIBUTING.md](https://github.com/sunlightlinux/slxbps/blob/main/CONTRIBUTING.md) |
| sldist | this guide: sldist has none of its own |
| .github | this guide |
| slmanifests | [CONTRIBUTING.md](https://github.com/sunlightlinux/slmanifests/blob/main/CONTRIBUTING.md) |
| ci | this guide: ci has none of its own |

## Finding the right repository

- A service, `slinitctl`, logind, the journal or PID 1: **slinit**
- Logging in, `pam_slinit.so`, `slpam-audit`, `libslinit-login`: **slpam**
- Installing the system: **slinstaller**
- The kernel's source or patches: **slkernel**; its `.config` and package recipe: **slpkgs**
- A package, its template or the mirror: **slpkgs**
- The Go port of the package manager itself (`xbps-query` and the other `xbps-*` tools): **slxbps**
- The live ISOs, the container image or the WSL distribution, and what goes into them: **sldist**
- A requirement, spec, plan or a write-up of a bug: **sldocs**
- The organization's profile and the default community files: **.github**
- What a `repo sync` checks out: **slmanifests**
- The Jenkins pipeline that builds the packages, and `slpkgs-build`, the script it runs: **ci**

Not sure? Open the issue where it seems closest; it can be moved.

## Reporting issues

- Search the project's existing issues first.
- Say which release or commit you ran, on what system, what you did, what
  you expected and what happened; paste the full output.
- **A security problem is not an issue.** Report it privately, as
  [SECURITY.md](SECURITY.md) describes.

## Submitting changes

1. Fork the repository and create a branch for the change.
2. Keep the change to what it is for: one concern per pull request.
3. Run the project's tests, as its CONTRIBUTING.md describes.
4. Open a pull request that says what changed, why, and how it was tested.

## License

Sunlight's own code is licensed under the Apache License 2.0; the kernel
is GPL-2.0, and imported upstream code keeps its licence. By contributing,
you agree that your contribution is licensed under the licence of the
repository you contribute to.

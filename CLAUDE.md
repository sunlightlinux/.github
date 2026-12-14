# CLAUDE.md

Guidance for LLM-assisted work in **.github**, the organization-wide
repository of Sunlight Linux on GitHub.

Nothing here is built, and every file is public the moment it lands on
`main`: `profile/README.md` is the organization's front page, and the
community files are shown in every repository that has none of its own.
CI checks form (`.github/scripts/check-org.sh`: links, headings, the
list of projects); run the script before committing. A weekly job
(`check-claims.yml`) asks Claude whether each statement of the profile
is in the project's README; it is advice after the fact, so a claim
that is wrong is still read by visitors first.

## 1. A claim you cannot check does not go in

The profile describes eleven projects. Every sentence about one of them
must be something that project's own README already says; check it
there before writing it. If the project's README does not say it, the
profile does not either.

## 2. Link, do not copy, anything that changes

Versions, counts and statuses go stale. The profile shows releases as
badges read from each repository's tags, and points to each project for
the rest. Do not write a version number or a count into these files by
hand. If something must be stated, link to where it is maintained.

## 3. The project's own file governs

`CONTRIBUTING.md`, `SECURITY.md` and the templates here are defaults for
a repository that has none. Keep them general enough to be right in any
Sunlight repository, and point to the project's own file rather than
restating its rules. A rule that only one project has belongs in that
project.

## 4. Scope

- `profile/README.md` lists the ten projects of the `repo` manifest
  ([slmanifests](https://github.com/sunlightlinux/slmanifests)), this
  repository among them, and `ci`, which the manifest does not check
  out (the maintainer's decision, 2026-12-09; `outside` in
  `check-org.sh`). Adding or removing a manifest project follows a
  change to the manifest, not the other way round.
- Other repositories outside the manifest (`linux-sunlight`) are not
  part of the public front page; do not add them to the profile.
- Do not add workflows, labels or settings files here as a side effect of
  an edit; each is a decision for the maintainer.

## 5. Surgical changes

Edit the file the request is about. If a neighbouring file is stale, say
so; do not fix it in the same change. Commits are signed off
(`git commit -s`) and keep ASCII quotes.

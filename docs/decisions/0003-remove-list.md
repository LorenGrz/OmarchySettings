# 0003. A hand-kept removal list for what Omarchy ships

## Status

Accepted

## Date

2026-11-30

## Context

(How the ArtCraft apps are installed changed in [ADR 0005](0005-artcraft-repo-first.md).)

This setup replaces several apps that Omarchy installs by default, plus Papers, pulled in as a dependency of `sushi`: LibreOffice and Pinta (replaced by the ten ArtCraft
apps, installed as their prebuilt `*craft-bin` packages (eight from the AUR, GridCraft and WordCraft from the Omarchy
repo) because building them from source takes hours), the
document viewers Evince and Papers (PDFs open in the default browser) with `sushi`, Nautilus's quick previewer, which
depends on Papers, Chromium (Chrome is the default browser; Omarchy web apps accept it) and the HEY web app. `packages.sh`
could only install, so a fresh Omarchy install plus this repo brought them all back, and the removals had to be
repeated by hand on each machine.

## Decision

`packages/remove.txt` lists what to remove, one item per line: a package name, or `webapp:<name>` for a web app
launcher. `packages.sh` removes them after installing everything else (so the replacements are already there), with
`omarchy pkg drop` (skips what is not installed) and `omarchy webapp remove`. Chrome is in the `defaults` group, so
`chromium` is kept, with a log line, when `--group apps` runs without Chrome installed. It runs in the `apps` group and in the
full run. `--export` does not generate it: the list is kept by hand.

The default browser and PDF handler that replace Chromium and the viewers are a separate decision:
[ADR 0004](0004-default-browser-opens-pdfs.md).

## Alternatives considered

- **Export the removals** (Omarchy base packages missing on this machine): rejected for now; the base list mixes
  hardware and install-time packages, so a missing one is not always a choice. The hand-kept list stays explicit.
- **Remove nothing, document it in the README**: every new machine repeats the manual step, which is what this fixes.

## Consequences

- An `omarchy update` that reinstalls one of these (a migration) brings it back until `packages.sh` runs again.
- `omarchy pkg drop` removes the whole list in one pacman transaction: if a dependency blocks one item, nothing is
  removed and the run logs it. A package that depends on a removed one has to be listed too (as `sushi` is).
- Adding a package back means deleting its line from `remove.txt`, or the next run removes it again.

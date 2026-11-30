# 0004. Default browser from a preference file, and it opens PDFs

## Status

Accepted

## Date

2026-11-30

## Context

Chromium (Omarchy's default browser) and the document viewers leave with `packages/remove.txt` (ADR 0003). The
author uses Chrome, and Omarchy web apps accept it (`omarchy-launch-webapp` takes `google-chrome*`). Without a viewer,
PDFs need a handler, and a fresh install should end up with the same browser.

## Decision

- `preferences/default-browser` holds an `omarchy default browser` name (`chrome`), like `preferences/current-theme`.
- `install.sh` (group `defaults` and full run) applies it with `omarchy default browser` and points `application/pdf`
  at the same desktop file (read with `omarchy-cmd-default-browser`; plain `xdg-settings get` answers Omarchy's
  `omarchy-browser.desktop` wrapper).
- `google-chrome` is in `packages/defaults.txt`, so the group that applies it also installs it. If the browser is
  missing, `install.sh` logs and skips: `omarchy default browser` would open an interactive installer instead.
- `OMARCHY_SETTINGS_DEFAULT_BROWSER=0` skips the step. The `post-update.d` hook sets it, like it skips the theme, so an
  update does not undo a browser picked from Omarchy's menu.

## Alternatives considered

- **Keep a PDF viewer** (Papers or zathura): one more app for what the browser already does; the author chose Chrome.
- **Track `mimeapps.list` in `dotfiles/`**: Omarchy and apps rewrite it, so a symlink into the repo would churn.

## Consequences

- PDFs open in Chrome, with no annotation tools; PDFCraft (ArtCraft) is installed for editing.
- Changing the browser for good means editing `preferences/default-browser`, or the next full `install.sh` sets it back.

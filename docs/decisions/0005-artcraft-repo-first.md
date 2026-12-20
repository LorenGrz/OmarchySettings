# 0005. ArtCraft from its own pacman repo first, `-bin` packages as fallback

## Status

Accepted. Changes how [ADR 0003](0003-remove-list.md) installs the ArtCraft apps that replace LibreOffice and Pinta.

## Date

2026-12-20

## Context

Two machines installed ArtCraft two ways: one with the prebuilt `*craft-bin` packages (GridCraft and WordCraft from the
Omarchy repo, the rest from the AUR), the other with the `ai.storyteller.*` packages of the third-party `[artcraft]`
pacman repo (getartcraft.com). Both are prebuilt, but `[artcraft]` installs in one pacman transaction, with no AUR
step, and also ships newer apps. A fresh Omarchy install does not have that repo configured.

## Decision

`packages/artcraft.txt` lists the apps by their `[artcraft]` name. `packages.sh` installs them from `[artcraft]` when
the repo is configured (the fastest path); otherwise it installs `<app>-bin` for each one, from the Omarchy repo when
it is there and from the AUR otherwise. `--export` writes an app installed either way back as its `ai.storyteller.*`
name, so neither `pacman.txt` nor `aur.txt` carries ArtCraft.

## Alternatives considered

- **Only `-bin` packages**: works on a fresh machine with no setup, but goes through the AUR and lags the repo.
- **Only `[artcraft]`, skipping when missing**: a fresh machine would end without an office suite, since `remove.txt`
  drops LibreOffice.
- **Add `[artcraft]` to `pacman.conf` from `packages.sh`**: trusting a third-party signing key is a security choice
  left to the person, not to a script.

## Consequences

- A machine that adds `[artcraft]` later keeps the apps it already has as `-bin`: the repo version conflicts with
  them, so `packages.sh` skips those and logs how to switch (`omarchy pkg drop <app>-bin`, then run it again).

# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

HIPPXE is a PXE (Pre-Boot Execution Environment) server management toolkit written in Bash. It automates downloading bootable Linux distribution ISOs and generating PXELinux VESAMENU boot menus. The project uses a plugin architecture where each distribution has its own `update.sh` script following a standardized declarative pattern.

## Running

```bash
# Update all distributions (downloads ISOs, regenerates all menus)
./update-images.sh

# Update specific distribution(s)
./update-images.sh ubuntu
./update-images.sh fedora centos
```

Requires: Bash 4.0+, wget, tput, standard coreutils. No build system or package manager.

## Architecture

### Core Libraries (sourced by update-images.sh)

- **files.sh** — File utilities: download (`getfile`), directory management (`check_directory`), string helpers (`getrev`, `getdirname`), recursive mirror (`getremotedir`), find/replace
- **colors.sh** — ANSI color constants (`FG_RED`, `BG_BLU`, `FX_BOLD_*`, `RESET`, etc.)
- **lines.sh** — Unicode box-drawing characters and box helpers (`box_start`, `box_line`, `box_end`, `box_boundary`)
- **output.sh** — PXE menu file generation (`output_menu_header`, `output_menu_entry_iso`, `output_menu_entry_linux`, `output_menu_entry_include`, `output_text_help`)

All library functions are `export -f`'d so they're available to child `update.sh` scripts.

### Orchestrator: update-images.sh

Scans root directory for subdirectories not in `EXCLUDES`, checks each for `update.sh`, executes it, then aggregates per-distro `default.menu` files into `images.menu`. The `EXCLUDES` array controls which directories are skipped (boot, pxelinux.cfg, tool directories).

### Distribution Plugin Pattern

Each distribution lives in its own directory (e.g., `ubuntu/`, `fedora/`) with an `update.sh` that declares configuration variables, then loops over versions/arches/options to download ISOs and generate menu entries. The standard variables are:

- `TITLE` / `SUBTITLE` — Display name and directory name
- `ROOT_PATH` — Mirror path on `BASE_HOST`
- `AVAILABLE_ARCHES` / `TARGET_ARCHES` — Architecture arrays
- `KNOWN_VERSIONS` / `TARGET_VERSIONS` — Version arrays
- `EXTENDED_OPTIONS` / `TARGET_OPTIONS` — Variant arrays (desktop, server, etc.)

Each script generates a `default.menu` file in its directory using `output_menu_*` functions.

### PXE Menu System

Uses PXELinux VESAMENU. Boot chain: `pxelinux.0` → `pxelinux.cfg/default` → includes `pxe.conf` (theme) + generated menus. Menu templates live in `pxelinux.cfg/template/`. The menu hierarchy is: main → images submenu → per-distro submenus.

## Conventions

- All scripts use `#!/usr/bin/env bash` (or `#!/bin/bash` in older distro scripts)
- UPPERCASE for exported/environment variables, lowercase for local
- Functions use `local VAR; VAR="$1"` pattern (declare then assign on separate lines)
- Console output is wrapped in `box_start()`/`box_line()`/`box_end()` styled output
- Theme colors use `THEME_1ST` through `THEME_ERR` variables
- Adding a new distribution: create `<distro>/update.sh` following the existing pattern — the orchestrator discovers it automatically

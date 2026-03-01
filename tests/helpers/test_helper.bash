#!/usr/bin/env bash
#
# Shared test helper — sourced by all BATS test files.
#
# Loads BATS libraries, sources project files in correct order,
# and sets deterministic environment variables.
#

_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
_PROJECT_DIR="$(cd "${_TEST_DIR}/.." && pwd)"

# Load BATS libraries
load "${_TEST_DIR}/libs/bats-support/load"
load "${_TEST_DIR}/libs/bats-assert/load"

# Deterministic terminal — forces colors.sh fallback branch
export TERM=dumb

# Source project files in dependency order:
#   colors.sh  — no deps
#   output.sh  — defines repeat_char (needed by lines.sh)
#   lines.sh   — uses repeat_char from output.sh
#   files.sh   — uses box_line from lines.sh
#   distro-common.sh — uses functions from all above
source "${_PROJECT_DIR}/colors.sh"
source "${_PROJECT_DIR}/output.sh"
source "${_PROJECT_DIR}/lines.sh"
source "${_PROJECT_DIR}/files.sh"
source "${_PROJECT_DIR}/distro-common.sh"

# Initialize globals that update-images.sh normally sets
export SPACER=''
export THEME_SPACER
THEME_SPACER=$(printf "%b" "${UR_DR}")
export THEME_BOX_DEFAULT_WIDTH=85
export SPACE=' '
export NULL=''

# Theme colors (empty under TERM=dumb, which is correct)
export THEME_1ST=$(echo -e "${FG_GRN}")
export THEME_2ND=$(echo -e "${FG_WHT}")
export THEME_3RD=$(echo -e "${FG_BLU}")
export THEME_4TH=$(echo -e "${FG_CYN}")
export THEME_WRN=$(echo -e "${FG_YLW}")
export THEME_ERR=$(echo -e "${FG_RED}")

# Download counters
export _TOTAL_DOWNLOADS=0
export _SUCCESSFUL_DOWNLOADS=0
export _FAILED_DOWNLOADS=0

# Dry run off by default
export DRY_RUN=0

#!/usr/bin/env bats

# --- TERM=dumb fallback ---

@test "colors: TERM=dumb sets RESET to empty" {
    TERM=dumb source "${BATS_TEST_DIRNAME}/../../colors.sh"
    [ -z "${RESET}" ]
}

@test "colors: TERM=dumb sets FG_* to empty" {
    TERM=dumb source "${BATS_TEST_DIRNAME}/../../colors.sh"
    [ -z "${FG_RED}" ]
    [ -z "${FG_GRN}" ]
    [ -z "${FG_BLU}" ]
    [ -z "${FG_WHT}" ]
}

@test "colors: TERM=dumb sets BG_* to empty" {
    TERM=dumb source "${BATS_TEST_DIRNAME}/../../colors.sh"
    [ -z "${BG_RED}" ]
    [ -z "${BG_GRN}" ]
    [ -z "${BG_BLU}" ]
}

@test "colors: TERM=dumb sets FX_* to empty" {
    TERM=dumb source "${BATS_TEST_DIRNAME}/../../colors.sh"
    [ -z "${FX_BOLD_ON}" ]
    [ -z "${FX_BOLD_OFF}" ]
    [ -z "${FX_ULNE_ON}" ]
    [ -z "${FX_REVERSE}" ]
}

# --- TERM unset fallback ---

@test "colors: TERM unset falls back to empty" {
    unset TERM
    source "${BATS_TEST_DIRNAME}/../../colors.sh"
    [ -z "${RESET}" ]
    [ -z "${FG_RED}" ]
    [ -z "${BG_BLU}" ]
}

# --- TERM=xterm (if tput available) ---

@test "colors: TERM=xterm sets RESET non-empty when tput available" {
    if ! command -v tput > /dev/null 2>&1; then
        skip "tput not available"
    fi
    TERM=xterm source "${BATS_TEST_DIRNAME}/../../colors.sh"
    [ -n "${RESET}" ]
}

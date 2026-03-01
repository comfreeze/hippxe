#!/usr/bin/env bats

setup() {
    load '../helpers/test_helper'
    TEST_TMPDIR="$(mktemp -d)"
    cd "${TEST_TMPDIR}"

    # Reset globals
    export TITLE="TestDistro"
    export SUBTITLE="testdistro"
    export CORE_DIR=""
    export START_DIR=""
    export OUTPUT_MENU_FILE=""
    export _TOTAL_DOWNLOADS=0
    export _SUCCESSFUL_DOWNLOADS=0
    export _FAILED_DOWNLOADS=0
    export DRY_RUN=1
}

teardown() {
    cd /
    rm -rf "${TEST_TMPDIR}"
}

# --- distro_init ---

@test "distro_init: sets CORE_DIR from SUBTITLE" {
    mkdir -p "${TEST_TMPDIR}/testdistro"
    distro_init
    [ "${CORE_DIR}" = "testdistro" ]
}

@test "distro_init: creates OUTPUT_MENU_FILE path" {
    mkdir -p "${TEST_TMPDIR}/testdistro"
    distro_init
    [[ "${OUTPUT_MENU_FILE}" == *"testdistro/default.menu" ]]
}

@test "distro_init: generates menu header in OUTPUT_MENU_FILE" {
    mkdir -p "${TEST_TMPDIR}/testdistro"
    distro_init
    [ -f "${OUTPUT_MENU_FILE}" ]
    run cat "${OUTPUT_MENU_FILE}"
    assert_output --partial "MENU TITLE TestDistro"
}

# --- distro_cleanup ---

@test "distro_cleanup: returns to START_DIR" {
    mkdir -p "${TEST_TMPDIR}/testdistro"
    distro_init
    local expected_dir="${START_DIR}"
    mkdir -p "${TEST_TMPDIR}/testdistro/subdir"
    cd "${TEST_TMPDIR}/testdistro/subdir"
    distro_cleanup
    [ "$(pwd)" = "${expected_dir}" ]
}

# --- run_distro_update ---

@test "run_distro_update: iterates VERSION x ARCH x OPTION with DRY_RUN" {
    mkdir -p "${TEST_TMPDIR}/testdistro"

    export TARGET_VERSIONS=("1.0" "2.0")
    export TARGET_ARCHES=("amd64")
    export TARGET_OPTIONS=("desktop" "server")

    function build_url() { URL="https://example.com"; }
    function build_filetarget() { FILETARGET="test-${VERSION}-${ARCH}-${OPTION}.iso"; }
    export -f build_url
    export -f build_filetarget

    run_distro_update

    # 2 versions x 1 arch x 2 options = 4 downloads
    [ "${_TOTAL_DOWNLOADS}" -eq 4 ]
}

# --- run_distro_update_no_options ---

@test "run_distro_update_no_options: iterates VERSION x ARCH only" {
    mkdir -p "${TEST_TMPDIR}/testdistro"

    export TARGET_VERSIONS=("1.0" "2.0")
    export TARGET_ARCHES=("amd64" "arm64")

    function build_url() { URL="https://example.com"; }
    function build_filetarget() { FILETARGET="test-${VERSION}-${ARCH}.iso"; }
    export -f build_url
    export -f build_filetarget

    run_distro_update_no_options

    # 2 versions x 2 arches = 4 downloads
    [ "${_TOTAL_DOWNLOADS}" -eq 4 ]
}

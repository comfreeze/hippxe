#!/usr/bin/env bats

setup() {
    load '../helpers/test_helper'
    TEST_TMPDIR="$(mktemp -d)"
    _TOTAL_DOWNLOADS=0
    _SUCCESSFUL_DOWNLOADS=0
    _FAILED_DOWNLOADS=0
}

teardown() {
    rm -rf "${TEST_TMPDIR}"
}

# --- getrev ---

@test "getrev: extracts field by dot delimiter" {
    run getrev "1.2.3" "." "2"
    assert_success
    assert_output "2"
}

@test "getrev: extracts field by hyphen delimiter" {
    run getrev "ubuntu-22-lts" "-" "2"
    assert_success
    assert_output "22"
}

@test "getrev: defaults to first field" {
    run getrev "1.2.3" "."
    assert_success
    assert_output "1"
}

@test "getrev: single-segment input returns whole string" {
    run getrev "foobar" "." "1"
    assert_success
    assert_output "foobar"
}

# --- getdirname ---

@test "getdirname: extracts last path component" {
    run getdirname "/var/lib/images/ubuntu"
    assert_success
    assert_output "ubuntu"
}

@test "getdirname: handles no-slash input" {
    run getdirname "ubuntu"
    assert_success
    assert_output "ubuntu"
}

@test "getdirname: extracts from full URL" {
    run getdirname "https://mirror.example.com/images/fedora"
    assert_success
    assert_output "fedora"
}

# --- getfile (DRY_RUN=1) ---

@test "getfile: DRY_RUN outputs dry run message" {
    DRY_RUN=1
    run getfile "https://example.com/path/to/image.iso"
    assert_success
    assert_output --partial "[DRY RUN]"
    assert_output --partial "image.iso"
}

@test "getfile: DRY_RUN increments download counters" {
    DRY_RUN=1
    getfile "https://example.com/file1.iso"
    getfile "https://example.com/file2.iso"
    [ "${_TOTAL_DOWNLOADS}" -eq 2 ]
    [ "${_SUCCESSFUL_DOWNLOADS}" -eq 2 ]
}

# --- check_directory ---

@test "check_directory: creates and enters new directory" {
    cd "${TEST_TMPDIR}"
    check_directory "${TEST_TMPDIR}" "newdir"
    [ "$(basename "$(pwd)")" = "newdir" ]
    [ -d "${TEST_TMPDIR}/newdir" ]
}

@test "check_directory: skips when TARGET matches ROOT dirname" {
    cd "${TEST_TMPDIR}"
    local dirname
    dirname=$(basename "${TEST_TMPDIR}")
    run check_directory "${TEST_TMPDIR}" "${dirname}"
    assert_success
}

@test "check_directory: DRY_RUN prevents directory creation" {
    DRY_RUN=1
    cd "${TEST_TMPDIR}"
    run check_directory "${TEST_TMPDIR}" "drydir"
    assert_success
    assert_output --partial "[DRY RUN]"
    [ ! -d "${TEST_TMPDIR}/drydir" ]
}

# --- getremotedir (DRY_RUN=1) ---

@test "getremotedir: DRY_RUN outputs dry run message" {
    DRY_RUN=1
    run getremotedir "https://example.com/mirror/" "*.html"
    assert_success
    assert_output --partial "[DRY RUN]"
    assert_output --partial "Would mirror"
}

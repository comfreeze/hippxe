#!/usr/bin/env bats

setup() {
    load '../helpers/test_helper'
    TEST_TMPDIR="$(mktemp -d)"
    OUTPUT_FILE="${TEST_TMPDIR}/test.menu"
}

teardown() {
    rm -rf "${TEST_TMPDIR}"
}

# --- output_menu_header ---

@test "output_menu_header: creates file with MENU TITLE" {
    output_menu_header "Ubuntu" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "MENU TITLE Ubuntu"
}

@test "output_menu_header: includes back_button template" {
    output_menu_header "Ubuntu" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "INCLUDE pxelinux.cfg/template/back_button"
}

@test "output_menu_header: overwrites existing content" {
    echo "OLD CONTENT" > "${OUTPUT_FILE}"
    output_menu_header "Fedora" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    refute_output --partial "OLD CONTENT"
    assert_output --partial "MENU TITLE Fedora"
}

# --- output_menu_entry_iso ---

@test "output_menu_entry_iso: correct LABEL with spaces converted to underscores" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_iso "ubuntu" "22.04" "amd64" "Desktop Edition" "ubuntu-22.04-desktop-amd64.iso" "Ubuntu" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "LABEL ubuntu-22.04-Desktop_Edition-iso"
}

@test "output_menu_entry_iso: correct MENU LABEL" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_iso "ubuntu" "22.04" "amd64" "desktop" "ubuntu-22.04-desktop-amd64.iso" "Ubuntu" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "MENU LABEL Ubuntu 22.04 - ISO (amd64-desktop)"
}

@test "output_menu_entry_iso: correct LINUX and INITRD" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_iso "ubuntu" "22.04" "amd64" "desktop" "ubuntu-22.04-desktop-amd64.iso" "Ubuntu" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "LINUX /boot/isolinux/memdisk"
    assert_output --partial "INITRD /ubuntu/22.04/ubuntu-22.04-desktop-amd64.iso"
}

@test "output_menu_entry_iso: correct APPEND" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_iso "ubuntu" "22.04" "amd64" "desktop" "ubuntu-22.04-desktop-amd64.iso" "Ubuntu" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "APPEND iso raw"
}

# --- output_menu_entry_linux ---

@test "output_menu_entry_linux: correct LABEL with spaces to hyphens" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_linux "Arch Linux" "/boot/vmlinuz" "/boot/initrd.img" "boot=live" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "LABEL Arch-Linux"
}

@test "output_menu_entry_linux: correct KERNEL and APPEND with initrd" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_linux "Arch" "/boot/vmlinuz" "/boot/initrd.img" "boot=live" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "KERNEL /boot/vmlinuz"
    assert_output --partial "APPEND initrd=/boot/initrd.img boot=live"
}

# --- output_menu_entry_include ---

@test "output_menu_entry_include: appends MENU INCLUDE line" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_include "ubuntu/default.menu" "Ubuntu" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "MENU INCLUDE ubuntu/default.menu Ubuntu"
}

# --- output_text_help ---

@test "output_text_help: generates TEXT HELP / ENDTEXT block" {
    echo "" > "${OUTPUT_FILE}"
    output_text_help "Boot Ubuntu 22.04 ISO" "${OUTPUT_FILE}"
    run cat "${OUTPUT_FILE}"
    assert_output --partial "TEXT HELP"
    assert_output --partial "Boot Ubuntu 22.04 ISO"
    assert_output --partial "ENDTEXT"
}

# --- Full flow ---

@test "full flow: multi-entry file has correct LABEL count" {
    output_menu_header "Test" "${OUTPUT_FILE}"
    output_menu_entry_iso "ubuntu" "22.04" "amd64" "desktop" "file1.iso" "Ubuntu" "${OUTPUT_FILE}"
    output_menu_entry_iso "ubuntu" "24.04" "amd64" "server" "file2.iso" "Ubuntu" "${OUTPUT_FILE}"
    output_menu_entry_iso "ubuntu" "24.04" "arm64" "desktop" "file3.iso" "Ubuntu" "${OUTPUT_FILE}"
    local count
    count=$(grep -c "^LABEL " "${OUTPUT_FILE}")
    [ "${count}" -eq 3 ]
}

#!/usr/bin/env bash
set -u
#
# Script to refresh Arch images - all channels
# - This script downloads specified Arch ISO images.
#
## Project
TITLE="Arch";
SUBTITLE="arch";
## Mirror Definition
ROOT_PATH="/archlinux/iso";
## Architecture targets
AVAILABLE_ARCHES=(amd64);
TARGET_ARCHES=(amd64);
## Available Versions
KNOWN_VERSIONS=(2016.12.01 2016.11.01 2016.10.01);
TARGET_VERSIONS=(2016.11.01 2016.12.01);
## Extended Options
EXTENDED_OPTIONS=()
## Option Selection
TARGET_OPTIONS=()

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${VERSION}"
}

function build_filetarget() {
    FILETARGET="archlinux-${VERSION}-dual.iso"
}

run_distro_update_no_options

#!/usr/bin/env bash
set -u
#
# Script to refresh Ubuntu images
# - This script downloads specified Ubuntu ISO images
#
## Project
TITLE="Ubuntu";
SUBTITLE="ubuntu";
## Mirror Definition
ROOT_PATH="/ubuntu-iso";
## Architecture targets
AVAILABLE_ARCHES=(amd64);
TARGET_ARCHES=(amd64);
## Available Versions
KNOWN_VERSIONS=(12.04.5 14.04.5 15.04 16.04.1 16.10);
TARGET_VERSIONS=(12.04.5 14.04.5 15.04 16.04.1 16.10);
## Extended Options
EXTENDED_OPTIONS=(desktop server alternate)
## Option Selection
TARGET_OPTIONS=(desktop server alternate)

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${VERSION}"
}

function build_filetarget() {
    FILETARGET="ubuntu-${VERSION}-${OPTION}-${ARCH}.iso"
}

run_distro_update

#!/usr/bin/env bash
set -u
#
# Script to refresh OpenSUSE images
# - This script downloads specified OpenSUSE images
#
## Project
TITLE="OpenSUSE";
SUBTITLE="opensuse";
## Mirror Definition
ROOT_PATH="/opensuse/distribution/leap";
## Architecture targets
AVAILABLE_ARCHES=(x86_64);
TARGET_ARCHES=(x86_64);
## Available Versions
KNOWN_VERSIONS=(42.1 42.2);
TARGET_VERSIONS=(42.1 42.2);
## Extended Options
EXTENDED_OPTIONS=()
## Option Selection
TARGET_OPTIONS=()

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${VERSION}/iso"
}

function build_filetarget() {
    FILETARGET="openSUSE-Leap-${VERSION}-NET-${ARCH}.iso"
}

run_distro_update_no_options

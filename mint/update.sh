#!/usr/bin/env bash
set -u
#
# Script to refresh Mint Linux images
# - This script downloads specified Mint ISO images.
#
## Project
TITLE="Mint";
SUBTITLE="mint";
## Mirror Definition
ROOT_PATH="/linuxmint/images/stable";
## Architecture targets
AVAILABLE_ARCHES=(64bit);
TARGET_ARCHES=(64bit);
## Available Versions
KNOWN_VERSIONS=(7 8 9 10 11 12 13 14 15 16 17 17.1 17.2 17.3 18 18.1);
TARGET_VERSIONS=(15 16 17.3 18.1);
## Extended Options
EXTENDED_OPTIONS=(cinnamon kde mate xfce cinnamon-dvd kde-dvd mate-dvd xfce-dvd cinnamon-nocodec kde-nocodec mate-nocodec xfce-nocodec cinnamon-oem kde-oem mate-oem xfce-oem);
## Option Selection
TARGET_OPTIONS=(cinnamon kde mate xfce);

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${VERSION}"
}

function build_filetarget() {
    FILETARGET="linuxmint-${VERSION}-${OPTION}-${ARCH}.iso"
}

run_distro_update

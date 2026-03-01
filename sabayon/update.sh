#!/usr/bin/env bash
set -u
#
# Script to refresh Sabayon images
# - This script downloads specified Sabayon ISO images.
#
## Project
TITLE="Sabayon";
SUBTITLE="sabayon";
## Mirror Definition
ROOT_PATH="/sabayonlinux/iso/monthly";
## Architecture targets
AVAILABLE_ARCHES=(amd64);
TARGET_ARCHES=(amd64);
## Available Versions
KNOWN_VERSIONS=(16.07 16.11);
TARGET_VERSIONS=(16.07 16.11);
## Extended Options
EXTENDED_OPTIONS=(GNOME KDE LXQt MATE Minimal Server SpinBase Xfce)
## Option Selection
TARGET_OPTIONS=(GNOME KDE LXQt MATE Minimal Server SpinBase Xfce)

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}"
}

function build_filetarget() {
    FILETARGET="Sabayon_Linux_${OPTION}_${ARCH}_${VERSION}.iso"
}

run_distro_update

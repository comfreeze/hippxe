#!/usr/bin/env bash
set -u
#
# Script to refresh Fedora images
# - This script downloads specified Fedora ISO images.
#
## Project
TITLE="Fedora";
SUBTITLE="fedora";
## Mirror Definition
ROOT_PATH="/fedora/linux/releases";
## Architecture targets
AVAILABLE_ARCHES=(x86_64 i686 i386);
TARGET_ARCHES=(x86_64);
## Available Versions
KNOWN_VERSIONS=(20 21 22 23 23-10 24 24-1.2 25);
TARGET_VERSIONS=(23 23-10 24 24-1.2);
## Extended Options
EXTENDED_OPTIONS=(Everything-netinst Server-dvd Server-DVD Server-netinst Live-Workstation Workstation-netinst Workstation-Live);
## Option Selection
TARGET_OPTIONS=(Everything-netinst Server-netinst Workstation-netinst Workstation-Live);

function build_url() {
    MAJOR_VERSION=$(echo "${VERSION}" | cut -d- -f1)
    local PRIMARY_OPTION
    PRIMARY_OPTION=$(echo "${OPTION}" | cut -d- -f1)
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${MAJOR_VERSION}/${PRIMARY_OPTION}/${ARCH}/iso"
}

function build_filetarget() {
    FILETARGET="Fedora-${OPTION}-${ARCH}-${VERSION}.iso"
}

run_distro_update

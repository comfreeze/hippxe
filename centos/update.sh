#!/usr/bin/env bash
set -u
#
# Script to refresh CentOS images
# - This script downloads specified CentOS ISO images.
#
## Project
TITLE="CentOS";
SUBTITLE="centos";
## Mirror Definition
ROOT_PATH="/centos";
## Architecture targets
AVAILABLE_ARCHES=(x86_64 i686);
TARGET_ARCHES=(x86_64);
## Available Versions
KNOWN_VERSIONS=(2 2.1 3 3.1 3.3 3.4 3.5 3.6 3.7 3.8 3.9 4 4.0 4.1 4.2 4.3 4.4 4.5 4.6 4.7 4.8 4.9 5 5.0 5.1 5.2 5.3 5.4 5.5 5.6 5.7 5.8 5.9 5.10 5.11 6 6.0 6.1 6.2 6.3 6.4 6.5 6.6 6.7 6.8 7 7.0.1406 7.1.1503 7.2.1511 7.3.1611);
TARGET_VERSIONS=(7.2.1511 7.3.1611);
## Extended Options
EXTENDED_OPTIONS=(DVD Everything LiveGNOME LiveKDE Minimal NetInstall)
## Option Selection
TARGET_OPTIONS=(DVD Everything LiveGNOME LiveKDE Minimal NetInstall)

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${VERSION}/isos/${ARCH}"
}

function build_filetarget() {
    MAJOR_VERSION=$(echo "${VERSION}" | cut -d. -f1)
    MINOR_VERSION=$(echo "${VERSION}" | cut -d. -f3)
    FILETARGET="CentOS-${MAJOR_VERSION}-${ARCH}-${OPTION}-${MINOR_VERSION}.iso"
}

run_distro_update

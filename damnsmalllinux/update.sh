#!/usr/bin/env bash
set -u
#
# Script to refresh Damn Small Linux images
# - This script downloads specified Damn Small Linux ISO Images.
#
## Project
TITLE="Damn Small Linux";
SUBTITLE="damnsmalllinux";
## Mirror Definition
PROTOCOL="http"
BASE_HOST="distro.ibiblio.org"
ROOT_PATH="/damnsmall";
## Architecture targets
AVAILABLE_ARCHES=(x86_64);
TARGET_ARCHES=(x86_64);
## Available Versions
KNOWN_VERSIONS=(4.4.10);
TARGET_VERSIONS=(4.4.10);
## Extended Options
EXTENDED_OPTIONS=("" -initrd -syslinux)
## Option Selection
TARGET_OPTIONS=("" -initrd -syslinux)

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/current"
}

function build_filetarget() {
    FILETARGET="dsl-${VERSION}${OPTION}.iso"
}

run_distro_update

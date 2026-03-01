#!/usr/bin/env bash
set -u
#
# Script to refresh Calculate images
# - This script downloads specified Calculate ISO images.
#
## Project
TITLE="Calculate";
SUBTITLE="calculate";
## Mirror Definition
ROOT_PATH="/calculate/release";
## Architecture targets
AVAILABLE_ARCHES=(x86_64 i686);
TARGET_ARCHES=(x86_64);
## Available Versions
KNOWN_VERSIONS=(15.17);
TARGET_VERSIONS=(15.17);
## Extended Options
EXTENDED_OPTIONS=(cds cld cldm cldx cls cmc css)
## Option Selection
TARGET_OPTIONS=(cds cld cldm cldx cls cmc css)

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${VERSION}"
}

function build_filetarget() {
    FILETARGET="${OPTION}-${VERSION}-${ARCH}.iso"
}

function build_display_option() {
    case ${OPTION} in
        "cld")  DISPLAY_OPTION="Desktop KDE"       ;;
        "cldm") DISPLAY_OPTION="Desktop MATE"       ;;
        "cldx") DISPLAY_OPTION="Desktop XFCE"       ;;
        "cds")  DISPLAY_OPTION="Directory Server"   ;;
        "cmc")  DISPLAY_OPTION="Media Center"        ;;
        "cls")  DISPLAY_OPTION="Scratch"             ;;
        "css")  DISPLAY_OPTION="Scratch Server"      ;;
    esac
}

run_distro_update

#!/usr/bin/env bash
set -u
#
# Script to refresh Ubuntu Installer images
# - This script downloads specified Ubuntu netboot installer images
#
## Project
TITLE="Ubuntu Installer";
SUBTITLE="ubuntu-installer";
## Mirror Definition
PROTOCOL="http"
BASE_HOST="archive.ubuntu.com"
ROOT_PATH="/ubuntu/dists";
## Architecture targets
AVAILABLE_ARCHES=(amd64);
TARGET_ARCHES=(amd64);
## Available Versions
KNOWN_VERSIONS=(precise trusty vivid wily xenial yakkety zesty);
TARGET_VERSIONS=(precise trusty vivid wily xenial yakkety zesty);
## Extended Options
EXTENDED_OPTIONS=()
## Option Selection
TARGET_OPTIONS=()
## Directory Specifications
VMLINUZ="linux"
PXEIMAGE="initrd.gz"
## Specific download exclusions
DL_EXCLUDES=( \
 pxelinux.0 \
 pxelinux.cfg \
 index.html \
 index.html\?C=M\;O=A \
 index.html\?C=M\;O=D \
 index.html\?C=N\;O=A \
 index.html\?C=N\;O=D \
 index.html\?C=S\;O=A \
 index.html\?C=S\;O=D \
 index.html\?\
)

distro_init
## Update selected versions
for VERSION in "${TARGET_VERSIONS[@]}"; do
    for ARCH in "${TARGET_ARCHES[@]}"; do
        # Create directory if necessary
        check_directory "$(pwd)" "${VERSION}"
        URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}/${VERSION}/main/installer-${ARCH}/current/images/netboot/ubuntu-installer/${ARCH}"
        ## Download the target file
        box_line "Fetching ${TITLE} - ${VERSION} Netboot Installer"
        getremotedir "${URL}/" "${DL_EXCLUDES[*]}"
        if [ -f "${VMLINUZ}" ] && [ -f "${PXEIMAGE}" ]; then
            KERNEL="${CORE_DIR}/${VERSION}/${VMLINUZ}"
            INITRD="${CORE_DIR}/${VERSION}/${PXEIMAGE}"
            ## Generate menu entry
            output_menu_entry_linux "${TITLE} ${VERSION}" "${KERNEL}" "${INITRD}" "" "${OUTPUT_MENU_FILE}"
            output_text_help "Boot ${TITLE} ${VERSION}" "${OUTPUT_MENU_FILE}"
            find_replace "ubuntu-installer/${ARCH}" "${CORE_DIR}/${VERSION}"
            find_replace "timeout 0" ""
        fi
        cd ..
    done
done
distro_cleanup

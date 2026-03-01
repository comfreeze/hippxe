#!/usr/bin/env bash
set -euo pipefail
## Resolve script directory for portable source paths
_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
## Import tools
source "${_SCRIPT_DIR}/files.sh"
source "${_SCRIPT_DIR}/lines.sh"
source "${_SCRIPT_DIR}/colors.sh"
source "${_SCRIPT_DIR}/output.sh"
source "${_SCRIPT_DIR}/distro-common.sh"
## Usage / Help
function show_help() {
    echo "Usage: $(basename "$0") [OPTIONS] [DISTRO ...]"
    echo ""
    echo "PXE server image updater — downloads bootable Linux ISOs and generates"
    echo "PXELinux VESAMENU boot menus."
    echo ""
    echo "Options:"
    echo "  -h, --help      Show this help message and exit"
    echo "  -n, --dry-run   Show what would be downloaded without downloading"
    echo ""
    echo "Examples:"
    echo "  $(basename "$0")                  Update all distributions"
    echo "  $(basename "$0") ubuntu           Update only Ubuntu"
    echo "  $(basename "$0") fedora centos    Update Fedora and CentOS"
    echo "  $(basename "$0") --dry-run arch   Preview Arch downloads"
}
## Parse arguments
export DRY_RUN=0
TARGETS=()
for arg in "$@"; do
    case "${arg}" in
        -h|--help)
            show_help
            exit 0
            ;;
        -n|--dry-run)
            DRY_RUN=1
            ;;
        -*)
            echo "Unknown option: ${arg}" >&2
            show_help >&2
            exit 1
            ;;
        *)
            TARGETS+=("${arg}")
            ;;
    esac
done
export TARGET="${TARGETS[*]:-}"
## Parent script for managing PXE pool of images
export TITLE="Untitled"
export SUBTITLE="Undefined"
## Architecture targets
export AVAILABLE_ARCHES=()
export TARGET_ARCHES=()
## Available Versions
export KNOWN_VERSIONS=()
export TARGET_VERSIONS=()
export VERSION_SEPARATOR="."
## Extended Options
export EXTENDED_OPTIONS=()
export TARGET_OPTIONS=()
## Mirror Definitions
export PROTOCOL="https"
export BASE_HOST="mirror.umd.edu"
export ROOT_PATH="/"
## Directory Definitions
export CORE_DIR=""
export DIRNAME=""
export START_DIR=""
## Output Generation
export OUTPUT_MENU_FILE=""
## General Excludes
export EXCLUDES=("boot" "pxelinux.cfg" "gparted" "memtest86" "systemrescuecd" "tests")
export NULL=""
export SPACE=' '
export SPACER=''
## Content
export _ROOT_DIR="${_SCRIPT_DIR}"
## Capture start time
_START_TIME=${SECONDS}
## Locale/UTF-8 check
if command -v locale > /dev/null 2>&1; then
    if ! locale charmap 2>/dev/null | grep -qi 'utf-\?8'; then
        echo "WARNING: Terminal does not appear to support UTF-8. Box-drawing characters may not render correctly."
    fi
fi
## Signal handling
trap 'cd "${_ROOT_DIR}"; echo "${RESET}"; exit 130' INT TERM
## Style configuration
export THEME_1ST=$(echo -e "${FG_GRN}")
export THEME_2ND=$(echo -e "${FG_WHT}")
export THEME_3RD=$(echo -e "${FG_BLU}")
export THEME_4TH=$(echo -e "${FG_CYN}")
export THEME_WRN=$(echo -e "${FG_YLW}")
export THEME_ERR=$(echo -e "${FG_RED}")
export THEME_SPACER=$(printf "%b" "${UR_DR}")
export THEME_BOX_DEFAULT_WIDTH=85
#
# Recursively update directory if it contains
# an update.sh script.
#
function process_dir() {
    local ITEM;     ITEM="$1";
    if [ -d "${ITEM}" ]; then
        box_start "${ITEM}" "${ALIGN_LEFT}"
        if [ -f "${ITEM}/update.sh" ]; then
            box_line "Update starting"
            local rc=0
            "${ITEM}/update.sh" || rc=$?
            if [ ${rc} -ne 0 ]; then
                box_line "WARNING: Update failed for ${ITEM} (exit code ${rc})"
            else
                box_line "Update complete"
            fi
        else
            box_line "Update script not found"
        fi
        box_end "${ITEM}"
    fi
}
## Dry run banner
if [ "${DRY_RUN}" = "1" ]; then
    echo "${THEME_WRN}*** DRY RUN MODE — no files will be downloaded ***${RESET}"
    echo ""
fi
## Start output
box_start "${_ROOT_DIR}"
if [ -z "${TARGET:-}" ]; then
    output_menu_header "Images" "${_ROOT_DIR}/images.menu"
    for ITEM in *; do
        if [[ ! ${EXCLUDES[*]} =~ "${ITEM}" ]]; then
            process_dir "${ITEM}"
            if [ -f "${ITEM}/default.menu" ]; then
                output_menu_entry_include "${ITEM}/default.menu" "${ITEM}" "${_ROOT_DIR}/images.menu"
            fi
        fi
    done
else
    for ITEM in ${TARGET[*]}; do
        process_dir "${ITEM}"
    done
fi
cd "${_ROOT_DIR}"
box_end "${_ROOT_DIR}"
## Summary report
_ELAPSED=$((SECONDS - _START_TIME))
_ELAPSED_MIN=$((_ELAPSED / 60))
_ELAPSED_SEC=$((_ELAPSED % 60))
echo ""
box_start "Summary" "${ALIGN_CENTER}"
box_line "Downloads attempted: ${_TOTAL_DOWNLOADS}"
box_line "Successful: ${_SUCCESSFUL_DOWNLOADS}"
if [ "${_FAILED_DOWNLOADS}" -gt 0 ]; then
    box_line "${THEME_ERR}Failed: ${_FAILED_DOWNLOADS}${RESET}"
else
    box_line "Failed: ${_FAILED_DOWNLOADS}"
fi
box_line "Elapsed time: ${_ELAPSED_MIN}m ${_ELAPSED_SEC}s"
if [ "${DRY_RUN}" = "1" ]; then
    box_line "${THEME_WRN}(Dry run — no files were downloaded)${RESET}"
fi
box_end "Summary"
echo "${RESET}"

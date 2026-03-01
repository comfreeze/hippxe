#!/usr/bin/env bash
#
# Common boilerplate for standard distro update scripts.
#
# Each distro script defines:
#   - Config variables (TITLE, SUBTITLE, ROOT_PATH, TARGET_ARCHES, TARGET_VERSIONS, TARGET_OPTIONS)
#   - build_url()         — receives VERSION, ARCH, OPTION; must set URL
#   - build_filetarget()  — receives VERSION, ARCH, OPTION; must set FILETARGET
#   - (optional) build_display_option() — receives OPTION; must set DISPLAY_OPTION
#
# Then calls: run_distro_update
#

## Initialize common distro variables and generate menu header
function distro_init() {
    CORE_DIR="${SUBTITLE}"
    START_DIR=$(pwd)
    trap 'cd "${START_DIR}"; exit 130' INT TERM
    OUTPUT_MENU_FILE="${START_DIR}/${CORE_DIR}/default.menu"
    output_menu_header "${TITLE}" "${OUTPUT_MENU_FILE}"
    check_directory "${START_DIR}" "${CORE_DIR}"
}

## Return to start directory
function distro_cleanup() {
    cd "${START_DIR}"
}

## Run the standard VERSION → ARCH → OPTION loop
function run_distro_update() {
    distro_init
    for VERSION in "${TARGET_VERSIONS[@]}"; do
        for ARCH in "${TARGET_ARCHES[@]}"; do
            check_directory "$(pwd)" "${VERSION}"
            for OPTION in "${TARGET_OPTIONS[@]}"; do
                build_url
                build_filetarget
                box_line "Fetching ${FILETARGET}"
                getfile "${URL}/${FILETARGET}" || true
                if [ -f "${FILETARGET}" ]; then
                    local DISPLAY_OPTION="${OPTION}"
                    if declare -f build_display_option > /dev/null 2>&1; then
                        build_display_option
                    fi
                    output_menu_entry_iso "${CORE_DIR}" "${VERSION}" "${ARCH}" "${DISPLAY_OPTION}" "${FILETARGET}" "${TITLE}" "${OUTPUT_MENU_FILE}"
                    output_text_help "Boot ${TITLE} ${VERSION} ISO" "${OUTPUT_MENU_FILE}"
                fi
            done
            cd ..
        done
    done
    distro_cleanup
}

## Run a VERSION → ARCH loop (no OPTION loop, for single-ISO distros)
function run_distro_update_no_options() {
    distro_init
    for VERSION in "${TARGET_VERSIONS[@]}"; do
        for ARCH in "${TARGET_ARCHES[@]}"; do
            check_directory "$(pwd)" "${VERSION}"
            build_url
            build_filetarget
            box_line "Fetching ${FILETARGET}"
            getfile "${URL}/${FILETARGET}" || true
            if [ -f "${FILETARGET}" ]; then
                output_menu_entry_iso "${CORE_DIR}" "${VERSION}" "${ARCH}" "NA" "${FILETARGET}" "${TITLE}" "${OUTPUT_MENU_FILE}"
                output_text_help "Boot ${TITLE} ${VERSION} ISO" "${OUTPUT_MENU_FILE}"
            fi
            cd ..
        done
    done
    distro_cleanup
}

## Expose functions
export -f distro_init
export -f distro_cleanup
export -f run_distro_update
export -f run_distro_update_no_options

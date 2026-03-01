#!/usr/bin/env bash
## Detect available download tool
if command -v wget > /dev/null 2>&1; then
    _DOWNLOADER="wget"
elif command -v curl > /dev/null 2>&1; then
    _DOWNLOADER="curl"
else
    echo "ERROR: Neither wget nor curl found. Please install one of them." >&2
    exit 1
fi
export _DOWNLOADER
## Detect sed variant for portable -i flag
if sed --version 2>/dev/null | grep -q 'GNU'; then
    _SED_INPLACE=(sed -i)
else
    _SED_INPLACE=(sed -i '')
fi
## Download counters
export _TOTAL_DOWNLOADS=0
export _SUCCESSFUL_DOWNLOADS=0
export _FAILED_DOWNLOADS=0
## General Tools
function getrev() {
    local RESULT;
    RESULT=$(echo "${1}" | cut -d"${2}" -f"${3-1}")
    echo "${RESULT}"
}
## Grab the last string after /
function getdirname() {
    local TARGET;   TARGET="$1";
    echo "${TARGET##*/}"
}
## Download remote file
function getfile() {
    local TARGET;   TARGET="$1"
    _TOTAL_DOWNLOADS=$((_TOTAL_DOWNLOADS + 1))
    if [ "${DRY_RUN:-0}" = "1" ]; then
        box_line "[DRY RUN] Would download: ${TARGET##*/}"
        _SUCCESSFUL_DOWNLOADS=$((_SUCCESSFUL_DOWNLOADS + 1))
        return 0
    fi
    local rc=0
    if [ "${_DOWNLOADER}" = "wget" ]; then
        wget -q -N --timeout=30 --tries=3 "${TARGET}" || rc=$?
    else
        curl -sSf -O --connect-timeout 30 --retry 3 "${TARGET}" || rc=$?
    fi
    if [ ${rc} -ne 0 ]; then
        _FAILED_DOWNLOADS=$((_FAILED_DOWNLOADS + 1))
        box_line "WARNING: Download failed (exit code ${rc}): ${TARGET##*/}"
    else
        _SUCCESSFUL_DOWNLOADS=$((_SUCCESSFUL_DOWNLOADS + 1))
    fi
    return ${rc}
}
## Mirror a remote directory
function getremotedir() {
    local TARGET;   TARGET="$1"
    local EXCLUDES; EXCLUDES="$2"
    if [ "${DRY_RUN:-0}" = "1" ]; then
        box_line "[DRY RUN] Would mirror: ${TARGET}"
        return 0
    fi
    if [ "${_DOWNLOADER}" != "wget" ]; then
        box_line "ERROR: Recursive mirror requires wget (curl cannot substitute)"
        return 1
    fi
    local ex=""
    for EXCLUDE in ${EXCLUDES}; do
        ex="${ex} -R ${EXCLUDE}";
    done
    wget -q -N -mk -w 3 -r -np -nH --cut-dirs=10 ${ex} "${TARGET}"
}
## Output Tools
## Create or change to directory
function check_directory() {
    local ROOT;   ROOT="$1"
    local TARGET; TARGET="$2"
    local DIR;    DIR=$(getdirname "${ROOT}")
    if [ ! "${TARGET}" == "${DIR}" ]; then
        if [ ! -d "${TARGET}" ]; then
            if [ "${DRY_RUN:-0}" = "1" ]; then
                box_line "[DRY RUN] Would create directory: ${TARGET}"
                return 0
            fi
            if ! mkdir -p "${TARGET}"; then
                box_line "ERROR: Failed to create directory ${TARGET}"
                return 1
            fi
            chmod a+r "${TARGET}"
        fi
        if ! cd "${TARGET}"; then
            box_line "ERROR: Failed to enter directory ${TARGET}"
            return 1
        fi
    fi
}
## Manipulation Helpers
function find_replace() {
    local TARGET;       TARGET="$1";
    local REPLACEMENT;  REPLACEMENT="$2";
    find . -type f -exec "${_SED_INPLACE[@]}" -e "s/${TARGET//\//\\\/}/${REPLACEMENT//\//\\\/}/g" {} \;
}
## Expose custom functions
export -f getrev;
export -f getdirname;
export -f getfile;
export -f getremotedir;
export -f check_directory;
export -f find_replace;
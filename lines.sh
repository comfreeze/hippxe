#!/usr/bin/env bash
#
# Line Drawing Characters (Unicode) — active subset
# See lines-reference.sh for the full character set.
#
## Solid Lines
export LR_RR='\u2500';          export UR_DR='\u2502';
## Cut Corners
export RR_DCR='\u256D';         export LR_DCR='\u256E';         export LR_UCR='\u256F';         export RR_UCR='\u2570';
## Mixed
export LR_RT='\u257C';          export LT_RR='\u257E';
## Solid Attached — Left
export LR_UR_DR='\u2524';
## Solid Attached — Right
export RR_UR_DR='\u251C';
## Alignment
export ALIGN_CENTER='center';
export ALIGN_RIGHT='right';
export ALIGN_LEFT='left';
## Box Types
export BOX_START='top';
export BOX_LINE='line';
export BOX_FINISH='bottom';
## Calculations
function real_length() {
    local expanded
    expanded=$(printf "%b" "$1")
    echo "${#expanded}"
}
## Box Helpers
### Boundary
function box_boundary() {
    local TITLE;            TITLE="${1-"Untitled"}";
    local POSITION;         POSITION="${2}";
    local ALIGNMENT;        ALIGNMENT="${3}";
    local WIDTH;            WIDTH="${4}";
    local PAD_CHAR;         PAD_CHAR="${5-${LR_RR}}";
    local TITLE_LENGTH;     TITLE_LENGTH=$(real_length "${TITLE}");
    local SPACER_LENGTH;    SPACER_LENGTH=$(real_length "${SPACER}")
    local FULL_LENGTH;      FULL_LENGTH=$(expr "${TITLE_LENGTH}" + "${SPACER_LENGTH}" + "${SPACER_LENGTH}" + 2);
    local FILL;
    local LPAD;             local RPAD;
    local LEDGE;            local REDGE;
    case ${POSITION} in
        #                   Left Edge               Right Edge
        "${BOX_START}")     LEDGE="${6-${RR_DCR}}";   REDGE="${7-${LR_DCR}}";     ;;
        "${BOX_FINISH}")    LEDGE="${6-${RR_UCR}}";   REDGE="${7-${LR_UCR}}";     ;;
        "${BOX_LINE}")      LEDGE="${6-"\u2002"}";    REDGE="${7-"\u2002"}";      ;;
        *)                  LEDGE="${6-${RR_UR_DR}}"; REDGE="${7-${LR_UR_DR}}";   ;;
    esac
    case ${ALIGNMENT} in
        "${ALIGN_LEFT}")
            FILL=$(expr "${WIDTH}" - "${FULL_LENGTH}");
            LPAD=$(repeat_char "${PAD_CHAR}" 4);
            RPAD=$(repeat_char "${PAD_CHAR}" $(expr "${FILL}" - 4));
        ;;
        "${ALIGN_RIGHT}")
            FILL=$(expr "${WIDTH}" - "${FULL_LENGTH}");
            LPAD=$(repeat_char "${PAD_CHAR}" $(expr "${FILL}" - 4));
            RPAD=$(repeat_char "${PAD_CHAR}" 4);
        ;;
        "${ALIGN_CENTER}")
            FILL=$(expr "${WIDTH}" - "${FULL_LENGTH}");
            FILL=$(expr "${FILL}" / 2);
            LPAD=$(repeat_char "${PAD_CHAR}" "${FILL}");
            RPAD=$(repeat_char "${PAD_CHAR}" "${FILL}");
            [[ ! $((TITLE_LENGTH % 2)) -eq 0 ]] && LPAD="${LPAD:1}"
        ;;
    esac
    printf "%s" "${SPACER}"
    printf "%b" "${LEDGE}"
    printf "%s" "${LPAD}${TITLE}${RPAD}";
    printf "%b" "${REDGE}"
    printf "%s" "${SPACER}"
    echo
}
### Title
function box_title() {
    local TITLE;         TITLE="${1-"Untitled"}"
    printf "%b\u2002%s\u2002%b" "${LR_RT}" "${TITLE}" "${LT_RR}"
}
### Start
function box_start() {
    box_boundary "$1" "${BOX_START}" "${2-${ALIGN_LEFT}}" "${3-${THEME_BOX_DEFAULT_WIDTH}}"
    SPACER="${SPACER}${THEME_SPACER}"
}
### End
function box_end() {
    local SPACER_LENGTH;        SPACER_LENGTH=$(real_length "${SPACER}")
    local THEME_SPACER_LENGTH;  THEME_SPACER_LENGTH=$(real_length "${THEME_SPACER}");
    local t;                    t=$(expr "${SPACER_LENGTH}" - "${THEME_SPACER_LENGTH}");
    SPACER="${SPACER:0:${t}}"
    box_boundary "$1" "${BOX_FINISH}" "${2-${ALIGN_RIGHT}}" "${3-${THEME_BOX_DEFAULT_WIDTH}}"
}
### Content
function box_line() {
    box_boundary "$1" "${BOX_LINE}" "${2-${ALIGN_LEFT}}" "${3-${THEME_BOX_DEFAULT_WIDTH}}" "\u2002"
}
## Expose custom functions
export -f real_length
export -f box_boundary
export -f box_title
export -f box_start
export -f box_end
export -f box_line

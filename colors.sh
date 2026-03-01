#!/usr/bin/env bash
## Color References
if command -v tput > /dev/null 2>&1 && [ -n "${TERM:-}" ] && [ "${TERM}" != "dumb" ]; then
    RESET=$(tput sgr0)
    # Foreground -------------- Background
    FG_BLK=$(tput setaf 0);      BG_BLK=$(tput setab 0);
    FG_RED=$(tput setaf 1);      BG_RED=$(tput setab 1);
    FG_GRN=$(tput setaf 2);      BG_GRN=$(tput setab 2);
    FG_YLW=$(tput setaf 3);      BG_YLW=$(tput setab 3);
    FG_BLU=$(tput setaf 4);      BG_BLU=$(tput setab 4);
    FG_MAG=$(tput setaf 5);      BG_MAG=$(tput setab 5);
    FG_CYN=$(tput setaf 6);      BG_CYN=$(tput setab 6);
    FG_WHT=$(tput setaf 7);      BG_WHT=$(tput setab 7);
    # Text Effects
    FX_BOLD_ON=$(tput bold);     FX_BOLD_OFF=$(tput dim);
    FX_ULNE_ON=$(tput smul);     FX_ULNE_OFF=$(tput rmul);
    FX_STDT_ON=$(tput smso);     FX_STDT_OFF=$(tput rmso);
    FX_REVERSE=$(tput rev)
else
    RESET=""
    FG_BLK=""; BG_BLK=""
    FG_RED=""; BG_RED=""
    FG_GRN=""; BG_GRN=""
    FG_YLW=""; BG_YLW=""
    FG_BLU=""; BG_BLU=""
    FG_MAG=""; BG_MAG=""
    FG_CYN=""; BG_CYN=""
    FG_WHT=""; BG_WHT=""
    FX_BOLD_ON="";  FX_BOLD_OFF=""
    FX_ULNE_ON="";  FX_ULNE_OFF=""
    FX_STDT_ON="";  FX_STDT_OFF=""
    FX_REVERSE=""
fi

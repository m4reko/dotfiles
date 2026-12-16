#!/bin/bash
input=$(cat)

PCT=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
CWD=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
WORKTREE=$(echo "$input" | jq -r '.workspace.git_worktree // empty')

BRANCH=""
if [ -n "$CWD" ] && cd "$CWD" 2>/dev/null && git rev-parse --git-dir >/dev/null 2>&1; then
    BRANCH=$(git branch --show-current 2>/dev/null)
fi
[ -z "$BRANCH" ] && [ -n "$WORKTREE" ] && BRANCH="$WORKTREE"

DISPLAY_DIR="${CWD/#$HOME/~}"

GRAY='\033[90m'; CYAN='\033[36m'; GREEN='\033[32m'; YELLOW='\033[33m'; RED='\033[31m'; RESET='\033[0m'

if [ -n "$PCT" ]; then
    PCT_INT=$(printf '%.0f' "$PCT")
    if [ "$PCT_INT" -ge 90 ]; then CTX_COLOR="$RED"
    elif [ "$PCT_INT" -ge 70 ]; then CTX_COLOR="$YELLOW"
    else CTX_COLOR="$GREEN"; fi
    CTX="${CTX_COLOR}ctx ${PCT_INT}%${RESET}"
else
    CTX="${GRAY}ctx --${RESET}"
fi

LINE1="$CTX"
[ -n "$BRANCH" ] && LINE1="$LINE1 ${GRAY}|${RESET} ${CYAN}${BRANCH}${RESET}"
[ -n "$DISPLAY_DIR" ] && LINE1="$LINE1 ${GRAY}|${RESET} ${DISPLAY_DIR}"

FIVE_PCT=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
FIVE_RESET=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
WEEK_PCT=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
WEEK_RESET=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

format_reset() {
    local reset_at="$1" now secs mins hrs days
    now=$(date +%s)
    secs=$(( reset_at - now ))
    [ "$secs" -le 0 ] && return
    mins=$(( secs / 60 ))
    hrs=$(( mins / 60 ))
    days=$(( hrs / 24 ))
    if [ "$days" -ge 1 ]; then
        printf '%dd%dh' "$days" "$(( hrs % 24 ))"
    elif [ "$hrs" -ge 1 ]; then
        printf '%dh%dm' "$hrs" "$(( mins % 60 ))"
    else
        printf '%dm' "$mins"
    fi
}

color_for_pct() {
    local p=$1
    if [ "$p" -ge 90 ]; then printf '%s' "$RED"
    elif [ "$p" -ge 70 ]; then printf '%s' "$YELLOW"
    else printf '%s' "$GREEN"; fi
}

LINE2=""
if [ -n "$FIVE_PCT" ]; then
    P=$(printf '%.0f' "$FIVE_PCT")
    C=$(color_for_pct "$P")
    SEG="${C}5h ${P}%${RESET}"
    if [ -n "$FIVE_RESET" ]; then
        R=$(format_reset "$FIVE_RESET")
        [ -n "$R" ] && SEG="$SEG ${GRAY}(resets ${R})${RESET}"
    fi
    LINE2="$SEG"
fi
if [ -n "$WEEK_PCT" ]; then
    P=$(printf '%.0f' "$WEEK_PCT")
    C=$(color_for_pct "$P")
    SEG="${C}7d ${P}%${RESET}"
    if [ -n "$WEEK_RESET" ]; then
        R=$(format_reset "$WEEK_RESET")
        [ -n "$R" ] && SEG="$SEG ${GRAY}(resets ${R})${RESET}"
    fi
    [ -n "$LINE2" ] && LINE2="$LINE2 ${GRAY}|${RESET} "
    LINE2="${LINE2}${SEG}"
fi
[ -z "$LINE2" ] && LINE2="${GRAY}limits unavailable${RESET}"

printf '%b\n%b' "$LINE1" "$LINE2"

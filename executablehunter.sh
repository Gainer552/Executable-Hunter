#!/usr/bin/env bash

set -euo pipefail

LOG_FILE="./paperless_executables_$(date +%F_%H-%M-%S).txt"

# Colors
RED="\e[31m"
YELLOW="\e[33m"
GREEN="\e[32m"
CYAN="\e[36m"
MAGENTA="\e[35m"
RESET="\e[0m"
BOLD="\e[1m"

# Detect package manager
PKG_QUERY=""
if command -v dpkg &>/dev/null; then
    PKG_QUERY="dpkg -S"
elif command -v rpm &>/dev/null; then
    PKG_QUERY="rpm -qf"
else
    echo "No supported package manager found (dpkg/rpm)." | tee "$LOG_FILE"
    exit 1
fi

# Header
HEADER=$(printf "%-60s %-10s %-10s %-8s %-10s %-20s %-12s %-64s %-10s\n" \
"PATH" "OWNER" "GROUP" "PERMS" "SIZE(KB)" "MODIFIED" "FS" "SHA256" "TYPE")

{
echo -e "${BOLD}${CYAN}Executable With No Package Lineage${RESET}"
echo "Not signed. No ownership metadata. No install history."
echo "Why it works: Real software leaves paperwork."
echo
echo "$HEADER"
echo "$(printf '%.0s-' {1..220})"
} | tee "$LOG_FILE"

export PKG_QUERY RED YELLOW GREEN CYAN MAGENTA RESET HEADER LOG_FILE

find / -xdev -type f -perm /111 2>/dev/null | while read -r file; do
    # Skip obvious virtual paths
    [[ "$file" =~ ^/(proc|sys|dev|run)/ ]] && continue

    # Skip packaged files
    if $PKG_QUERY "$file" &>/dev/null; then
        continue
    fi

    # Collect metadata
    OWNER=$(stat -c %U "$file" 2>/dev/null || echo "?")
    GROUP=$(stat -c %G "$file" 2>/dev/null || echo "?")
    PERMS=$(stat -c %A "$file" 2>/dev/null || echo "?")
    SIZE=$(stat -c %s "$file" 2>/dev/null | awk '{printf "%.1f", $1/1024}')
    MODIFIED=$(stat -c %y "$file" 2>/dev/null | cut -d'.' -f1)
    FS=$(stat -c %m "$file" 2>/dev/null || echo "?")
    TYPE=$(file -b "$file" 2>/dev/null | cut -d',' -f1)
    HASH=$(sha256sum "$file" 2>/dev/null | awk '{print $1}')

    # Color logic
    COLOR="$GREEN"
    [[ "$OWNER" == "root" ]] && COLOR="$YELLOW"
    [[ "$TYPE" =~ ELF ]] && COLOR="$RED"

    LINE=$(printf "%-60s %-10s %-10s %-8s %-10s %-20s %-12s %-64s %-10s\n" \
    "$file" "$OWNER" "$GROUP" "$PERMS" "$SIZE" "$MODIFIED" "$FS" "$HASH" "$TYPE")

    echo -e "${COLOR}${LINE}${RESET}" | tee -a "$LOG_FILE"

done

# Lock the log file
if command -v chattr &>/dev/null; then
    chattr +i "$LOG_FILE"
fi

echo
echo -e "${BOLD}${MAGENTA}Log saved and made immutable:${RESET} $LOG_FILE"

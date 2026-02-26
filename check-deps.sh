#!/usr/bin/env bash
#
# check-deps.sh — Check that all build dependencies are installed.
#

set -uo pipefail

# ── Colors ───────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

pass=0
fail=0

check_program() {
    local name="$1"
    local cmd="$2"
    local min_version="${3:-}"

    if command -v "$cmd" >/dev/null 2>&1; then
        local version
        version=$("$cmd" --version 2>&1 | head -1 | grep -oP '[\d]+\.[\d]+[\.\d]*' | head -1)
        printf "  ${GREEN}✓${RESET}  %-24s ${GREEN}%s${RESET}\n" "$name" "${version:-found}"
        ((pass++))
    else
        printf "  ${RED}✗${RESET}  %-24s ${RED}not found${RESET}\n" "$name"
        ((fail++))
    fi
}

check_pkg() {
    local name="$1"
    local pkg="$2"
    local min_version="${3:-}"

    if pkg-config --exists "$pkg" 2>/dev/null; then
        local version
        version=$(pkg-config --modversion "$pkg" 2>/dev/null)
        printf "  ${GREEN}✓${RESET}  %-24s ${GREEN}%s${RESET}\n" "$name" "${version:-found}"
        ((pass++))
    else
        printf "  ${RED}✗${RESET}  %-24s ${RED}not found${RESET}\n" "$name"
        ((fail++))
    fi
}

echo ""
printf "${BOLD}${BLUE}  Build Dependencies${RESET}\n"
echo "  ──────────────────────────────────────"

check_program "Meson"               "meson"
check_program "Ninja"               "ninja"
check_program "Vala compiler"       "valac"
check_program "Blueprint compiler"  "blueprint-compiler"

echo ""
printf "${BOLD}${BLUE}  Libraries${RESET}\n"
echo "  ──────────────────────────────────────"

check_pkg "GLib (>= 2.76)"          "glib-2.0"
check_pkg "GTK 4 (>= 4.12)"        "gtk4"
check_pkg "libadwaita (>= 1.4)"     "libadwaita-1"

echo ""
printf "${BOLD}${BLUE}  Optional${RESET}\n"
echo "  ──────────────────────────────────────"

check_program "Flatpak"             "flatpak"
check_program "Flatpak Builder"     "flatpak-builder"
check_program "desktop-file-validate" "desktop-file-validate"
check_program "appstreamcli"        "appstreamcli"

echo ""
echo "  ──────────────────────────────────────"

if [[ $fail -eq 0 ]]; then
    printf "  ${GREEN}${BOLD}All %d dependencies found.${RESET}\n" "$pass"
else
    printf "  ${GREEN}%d found${RESET}, ${RED}${BOLD}%d missing${RESET}\n" "$pass" "$fail"
    echo ""
    printf "  ${YELLOW}Install missing packages:${RESET}\n"
    printf "    ${BOLD}Ubuntu:${RESET} sudo apt install meson valac libgtk-4-dev libadwaita-1-dev blueprint-compiler\n"
    printf "    ${BOLD}Fedora:${RESET} sudo dnf install meson vala gtk4-devel libadwaita-devel blueprint-compiler\n"
fi
echo ""

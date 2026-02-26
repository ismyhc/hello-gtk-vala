#!/usr/bin/env bash
#
# rename-project.sh — Rename this GTK4/Adwaita/Vala template project.
#
# Usage:
#   ./rename-project.sh com.github.yourname.MyApp "My App" yourname
#
# Arguments:
#   $1  New application ID   (e.g. com.github.yourname.MyApp)
#   $2  Human-readable name  (e.g. "My App")
#   $3  Developer name        (e.g. "yourname")
#

set -euo pipefail

# ── Defaults (what we're replacing) ──────────────────────────────────────
OLD_APP_ID="com.example.HelloGtkVala"
OLD_NAME="Hello GTK Vala"
OLD_PROJECT="hello-gtk-vala"
OLD_NAMESPACE="HelloGtkVala"
OLD_DEVELOPER="Developer"

# ── Parse arguments ──────────────────────────────────────────────────────
if [[ $# -lt 2 ]]; then
    echo "Usage: $0 <app-id> <human-name> [developer-name]"
    echo ""
    echo "  app-id        Reverse-DNS application ID  (e.g. com.github.yourname.MyApp)"
    echo "  human-name    Human-readable app name      (e.g. \"My App\")"
    echo "  developer-name  Developer name             (e.g. \"yourname\")"
    echo ""
    echo "Example:"
    echo "  $0 com.github.alice.CoolApp \"Cool App\" alice"
    exit 1
fi

NEW_APP_ID="$1"
NEW_NAME="$2"
NEW_DEVELOPER="${3:-Developer}"

# ── Derive values ────────────────────────────────────────────────────────
# Namespace = last segment of app ID (e.g. com.github.alice.CoolApp -> CoolApp)
# But we want the full PascalCase namespace from the ID parts
# e.g. com.github.alice.CoolApp -> CoolApp
NEW_NAMESPACE="${NEW_APP_ID##*.}"

# Resource path: com.github.alice.CoolApp -> /com/github/alice/CoolApp
OLD_RESOURCE_PATH=$(echo "$OLD_APP_ID" | tr '.' '/')
NEW_RESOURCE_PATH=$(echo "$NEW_APP_ID" | tr '.' '/')

# Project slug (kebab-case): "Cool App" -> "cool-app"
NEW_PROJECT=$(echo "$NEW_NAME" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')

# Underscore variant for C identifiers: "hello-gtk-vala" -> "hello_gtk_vala"
OLD_CNAME=$(echo "$OLD_PROJECT" | tr '-' '_')
NEW_CNAME=$(echo "$NEW_PROJECT" | tr '-' '_')

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Renaming project                                           ║"
echo "╠══════════════════════════════════════════════════════════════╣"
printf "║  App ID:     %-46s ║\n" "$OLD_APP_ID -> $NEW_APP_ID"
printf "║  Name:       %-46s ║\n" "$OLD_NAME -> $NEW_NAME"
printf "║  Project:    %-46s ║\n" "$OLD_PROJECT -> $NEW_PROJECT"
printf "║  Namespace:  %-46s ║\n" "$OLD_NAMESPACE -> $NEW_NAMESPACE"
printf "║  C name:     %-46s ║\n" "$OLD_CNAME -> $NEW_CNAME"
printf "║  Developer:  %-46s ║\n" "$OLD_DEVELOPER -> $NEW_DEVELOPER"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
read -rp "Proceed? [y/N] " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

# ── Helper: portable in-place sed ────────────────────────────────────────
sedi() {
    if sed --version >/dev/null 2>&1; then
        sed -i "$@"   # GNU sed
    else
        sed -i '' "$@" # macOS sed
    fi
}

# ── 1. Rename files that contain the old app ID ─────────────────────────
echo "Renaming files..."

rename_file() {
    local src="$1"
    local dst="$2"
    if [[ -f "$src" ]]; then
        mv "$src" "$dst"
        echo "  $src -> $dst"
    fi
}

# Flatpak manifest
rename_file "$OLD_APP_ID.json" "$NEW_APP_ID.json"

# Desktop file
rename_file "data/$OLD_APP_ID.desktop.in" "data/$NEW_APP_ID.desktop.in"

# Metainfo
rename_file "data/$OLD_APP_ID.metainfo.xml.in" "data/$NEW_APP_ID.metainfo.xml.in"

# GSchema
rename_file "data/$OLD_APP_ID.gschema.xml" "data/$NEW_APP_ID.gschema.xml"

# Icon
rename_file "data/icons/hicolor/scalable/apps/$OLD_APP_ID.svg" \
            "data/icons/hicolor/scalable/apps/$NEW_APP_ID.svg"

# GResource XML
rename_file "src/$OLD_PROJECT.gresource.xml" "src/$NEW_PROJECT.gresource.xml"

# ── 2. Replace strings inside files ─────────────────────────────────────
echo ""
echo "Replacing strings in files..."

# Collect all text files to modify
FILES=(
    "meson.build"
    "src/meson.build"
    "src/main.vala"
    "src/application.vala"
    "src/window.vala"
    "src/window.blp"
    "src/$NEW_PROJECT.gresource.xml"
    "data/meson.build"
    "data/$NEW_APP_ID.desktop.in"
    "data/$NEW_APP_ID.metainfo.xml.in"
    "data/$NEW_APP_ID.gschema.xml"
    "$NEW_APP_ID.json"
    "po/POTFILES"
    "README.md"
)

# Also include any .po files
for po in po/*.po; do
    [[ -f "$po" ]] && FILES+=("$po")
done

for f in "${FILES[@]}"; do
    if [[ -f "$f" ]]; then
        # Order matters: replace longer/more-specific strings first
        sedi "s|$OLD_APP_ID|$NEW_APP_ID|g" "$f"
        sedi "s|$OLD_RESOURCE_PATH|$NEW_RESOURCE_PATH|g" "$f"
        sedi "s|$OLD_NAME|$NEW_NAME|g" "$f"
        sedi "s|$OLD_PROJECT|$NEW_PROJECT|g" "$f"
        sedi "s|$OLD_NAMESPACE|$NEW_NAMESPACE|g" "$f"
        sedi "s|$OLD_CNAME|$NEW_CNAME|g" "$f"
        sedi "s|$OLD_DEVELOPER|$NEW_DEVELOPER|g" "$f"
        echo "  updated $f"
    fi
done

echo ""
echo "Done! Your project has been renamed to '$NEW_NAME' ($NEW_APP_ID)."
echo ""
echo "Next steps:"
echo "  1. Review the changes:  git diff"
echo "  2. Rebuild:             meson setup build --reconfigure && meson compile -C build"
echo "  3. Regenerate .pot:     meson compile -C build $NEW_PROJECT-pot"
echo "  4. Update .po files:    meson compile -C build $NEW_PROJECT-update-po"
echo "  5. Build with Flatpak:  flatpak-builder --user --install --force-clean build-flatpak $NEW_APP_ID.json"
echo "  6. Run:                 flatpak run $NEW_APP_ID"
echo "  7. You can delete this script if you no longer need it."

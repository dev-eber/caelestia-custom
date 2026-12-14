#!/usr/bin/env bash
# Apply the Całestia custom patch to a shell checkout and optionally build it.
#
#   ./install.sh [--source DIR] [--build] [--restart] [--helper]
#
# The default source directory is the current directory when it is a Całestia
# checkout, otherwise ~/caelestia. The patch is only applied when it applies
# cleanly; a shell already carrying it is reported and left alone.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH="$ROOT/caelestia-2.8.0-custom.patch"
SOURCE=""
DO_BUILD=0
DO_RESTART=0
DO_HELPER=0

usage() {
    sed -n '2,8s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --source)
            [[ $# -ge 2 ]] || { echo "--source needs a directory" >&2; exit 2; }
            SOURCE="$2"
            shift 2
            ;;
        --build) DO_BUILD=1; shift ;;
        --restart) DO_RESTART=1; shift ;;
        --helper) DO_HELPER=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

if [[ -z "$SOURCE" ]]; then
    if [[ -f "$PWD/shell/shell.qml" ]]; then
        SOURCE="$PWD"
    else
        SOURCE="$HOME/caelestia"
    fi
fi

[[ -f "$SOURCE/shell/shell.qml" ]] || {
    echo "not a Całestia checkout: $SOURCE (expected shell/shell.qml)" >&2
    exit 1
}
[[ -f "$PATCH" ]] || { echo "missing patch: $PATCH" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git is required" >&2; exit 1; }

echo "Całestia checkout: $SOURCE"
echo "HEAD: $(git -C "$SOURCE" rev-parse --short HEAD 2>/dev/null || echo 'not a git repository')"

if git -C "$SOURCE" apply --reverse --check "$PATCH" >/dev/null 2>&1; then
    echo "patch is already applied; skipping"
elif git -C "$SOURCE" apply --check "$PATCH"; then
    git -C "$SOURCE" apply "$PATCH"
    echo "patch applied"
else
    echo "patch does not apply cleanly to this checkout; rebuild it against this version" >&2
    exit 1
fi

if ((DO_HELPER)); then
    sudo install -m 0755 "$ROOT/helpers/dsh-hotspot" /usr/local/sbin/dsh-hotspot
    echo "installed /usr/local/sbin/dsh-hotspot"
    echo "Install the sudoers rule as well (replace USER with your login name):"
    echo "  sed \"s/^USER /$USER /\" \"$ROOT/helpers/90-caelestia-hotspot.sudoers.example\" \\"
    echo "    | sudo tee /etc/sudoers.d/90-caelestia-hotspot >/dev/null"
    echo "  sudo chmod 0440 /etc/sudoers.d/90-caelestia-hotspot"
    echo "  sudo visudo -cf /etc/sudoers.d/90-caelestia-hotspot"
fi

if ((DO_BUILD)); then
    (cd "$SOURCE" && bash scripts/08-build-shell.sh)
fi

if ((DO_RESTART)); then
    systemctl --user restart caelestia-shell.service
    echo "shell restarted"
fi

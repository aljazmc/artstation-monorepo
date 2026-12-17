#!/bin/bash

## Blender and Ruff of artstation-monorepo, in Docker (aljazmc/blender-debian, as in the CI):
##
##   ./project.sh png <project>      render frame 100 into build/<project>100.png
##   ./project.sh mp4 <project>      render the animation into build/<project>.mp4
##   ./project.sh blend <project>    save the scene into blend/<project>.blend, to open in Blender
##   ./project.sh lint               lint with Ruff, as the CI does
##   ./project.sh fix                write the fixes of Ruff
##   ./project.sh blender <args>     run Blender, e.g. ./project.sh blender --version
##   ./project.sh shell              a shell in the container

set -euo pipefail

cd "$(dirname "$0")"

export HOST_UID HOST_GID
HOST_UID=$(id -u)
HOST_GID=$(id -g)

run() {
    docker compose --progress quiet run --rm blender "$@"
}

## export_project <script> <project> <command>: runs an exporter of the root on a project
export_project() {
    [ -n "${2:-}" ] || { echo "usage: ./project.sh ${3} <project>" >&2; exit 1; }
    run blender -b --python-exit-code 1 -P "$1" -- "$2"
}

case "${1:-}" in
    png) export_project exportpng100.py "${2:-}" png ;;
    mp4) export_project exportmp4.py "${2:-}" mp4 ;;
    blend) export_project saveblend.py "${2:-}" blend ;;
    lint) run ruff check --no-cache . ;;
    fix) run ruff check --no-cache --fix . ;;
    blender) shift; run blender "$@" ;;
    shell) run bash ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac

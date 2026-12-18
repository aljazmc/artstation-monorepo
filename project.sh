#!/bin/bash

## Blender and Ruff of artstation-monorepo, in Docker (aljazmc/blender-debian, as in the CI):
##
##   ./project.sh png <project>      render frame 100 into build/<project>100.png
##   ./project.sh mp4 <project>      render the animation into build/<project>.mp4
##   ./project.sh blend <project>    save the scene into blend/<project>.blend, to open in Blender
##   ./project.sh check [project]    build and save the scene of every project, or of one, in
##                                   Blender without a window and without rendering, as the
##                                   release workflow does before a release
##   ./project.sh lint               lint with Ruff, as the CI does
##   ./project.sh fix                write the fixes of Ruff
##   ./project.sh blender <args>     run Blender, e.g. ./project.sh blender --version
##   ./project.sh clean [-n]         remove build/, blend/ and the caches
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

## check [project]: builds the scene of every project of .github/packages.sh, or of
## the one given, with saveblend.py, which runs the whole script without rendering
check() {
    local projects=() project
    if [ -n "${1:-}" ]; then
        .github/packages.sh path "$1" > /dev/null
        projects=("$1")
    else
        mapfile -t projects < <(.github/packages.sh list)
    fi
    for project in "${projects[@]}"; do
        rm -f "blend/$project.blend"
        run blender -b --factory-startup --python-exit-code 1 -P saveblend.py -- "$project" > /dev/null
        [ -s "blend/$project.blend" ] || { echo "$project: no blend/$project.blend" >&2; exit 1; }
        echo "$project: ok"
    done
}

clean() {

    ## Removes build/, blend/, Ruff's cache and Python's bytecode, after
    ## stopping the containers: ./project.sh clean [-n], -n listing them only;
    ## without -n it prints nothing unless something fails. It works in the
    ## repository of this script whichever directory it runs from, and removes
    ## only files git ignores and does not track, so never a committed file, a
    ## secret or the editor's and Claude's files.
    local dry=""
    case "${1:-}" in
        "") ;;
        -n | --dry-run) dry=1 ;;
        *)
            echo "usage: ./project.sh clean [-n]" >&2
            exit 1
            ;;
    esac

    local root
    root=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
    cd "$root" || exit 1
    if [[ "$(git rev-parse --show-toplevel 2> /dev/null)" != "$root" ]]; then
        echo "clean: $root is not the root of a git repository, nothing removed" >&2
        exit 1
    fi

    # whole folders, each only if git ignores it and tracks nothing in it
    local folders=(build blend .ruff_cache) folder
    # Python's bytecode, wherever it was written
    while IFS= read -r -d '' folder; do
        folders+=("${folder#./}")
    done < <(find . \( -name .git -o -name node_modules \) -prune -o -type d -name __pycache__ -print0)

    # generated files anywhere else, by name
    local files=() file
    while IFS= read -r -d '' file; do
        case "${file##*/}" in
            *.pyc)
                files+=("$file")
                ;;
        esac
    done < <(git ls-files -z --others --ignored --exclude-standard -- . "${folders[@]/#/:!:}")

    local remove=()
    for folder in "${folders[@]}"; do
        [[ -e "$folder" ]] || continue
        if ! git check-ignore -q "$folder/"; then
            echo "clean: keeping $folder, git does not ignore it" >&2
        elif [[ -n "$(git ls-files -- "$folder")" ]]; then
            echo "clean: keeping $folder, git tracks files in it" >&2
        else
            remove+=("$folder")
        fi
    done
    remove+=("${files[@]}")

    if [[ -n "$dry" ]]; then
        if docker info > /dev/null 2>&1; then
            echo "would stop and remove the containers and the network"
        fi
        for file in "${remove[@]}"; do
            echo "would remove $file"
        done
        return 0
    fi

    if docker info > /dev/null 2>&1; then
        docker compose --progress quiet down --volumes --remove-orphans
    fi
    for file in "${remove[@]}"; do
        rm -rf -- "$file"
    done

}

case "${1:-}" in
    png) export_project exportpng100.py "${2:-}" png ;;
    mp4) export_project exportmp4.py "${2:-}" mp4 ;;
    blend) export_project saveblend.py "${2:-}" blend ;;
    check) check "${2:-}" ;;
    lint) run ruff check --no-cache . ;;
    fix) run ruff check --no-cache --fix . ;;
    blender) shift; run blender "$@" ;;
    shell) run bash ;;
    clean) shift; clean "$@" ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac

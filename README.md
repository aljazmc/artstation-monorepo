# artstation-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Blender: 5.2](https://img.shields.io/badge/Blender-5.2-e87d0d?logo=blender&logoColor=white)](https://www.blender.org/)
[![Output: PNG · MP4 · .blend](https://img.shields.io/badge/output-PNG%20%C2%B7%20MP4%20%C2%B7%20.blend-0a7bbb)](#usage)
[![Docker: aljazmc/blender-debian](https://img.shields.io/badge/Docker-aljazmc%2Fblender--debian-2496ed?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/blender-debian)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#continuous-integration)

A monorepo of Blender scenes for [ArtStation](https://www.artstation.com/), each built by a Python script. Every project has its own folder; three exporters at the root turn a project into an image, a video or a `.blend` file.

## Repository layout

| Path | Purpose |
| --- | --- |
| `<project>/<name>.py` | One project. Its folder is named `<name>` or `<theme>-<name>`, for example `starter/starter.py`. |
| `exportpng100.py` | Renders frame 100 of a project to `build/<project>100.png` at 1920×1080, RGBA. |
| `exportmp4.py` | Renders a project's animation to `build/<project>.mp4` at 1920×1080, H.264. |
| `saveblend.py` | Saves a project's scene to `blend/<project>.blend`, for opening in Blender. |
| `.github/act/ci.yml` | The local continuous integration workflow. |
| `.github/packages.sh` | The packages, their versions and release tags, shared by the local CI and the release workflow. |
| `.github/workflows/publish.yml` | The release workflow. Only its `lint` job (ShellCheck and Ruff) is active until there is something to release. |

## Projects

A project's script builds its scene with `bpy` and defines `load_project(target)`. The function builds the scene, creates the folder `target` at the root of the repository and returns the path of the output without an extension, for example `build/starter`. The exporters run the script with `runpy` and append the extension. Scripts are self-contained and never import one another.

`starter/` is a cube that completes one full turn in 10 seconds. To create a new project, copy `starter/` to `<name>/`, rename the script to `<name>.py` and change its scene.

## Usage

Blender and Ruff run in Docker, in [`aljazmc/blender-debian`](https://hub.docker.com/r/aljazmc/blender-debian), the same image the CI uses, so nothing needs to be installed on the host:

```sh
./project.sh png starter      # render build/starter100.png
./project.sh mp4 starter      # render build/starter.mp4
./project.sh blend starter    # save blend/starter.blend, for opening in Blender
./project.sh check [project]  # build and save every project's scene, or one, without rendering
./project.sh lint             # lint with Ruff
./project.sh fix              # apply Ruff's fixes
./project.sh blender <args>   # run any Blender command, e.g. ./project.sh blender --version
./project.sh clean [-n]       # remove build/, blend/ and the caches (-n only lists them)
./project.sh shell            # open a shell in the container
```

`docker-compose.yml` runs every command as the host user on the repository, so the files it writes belong to that user. The image is pinned by tag and digest. `build/` and `blend/` are ignored by git.

Blender renders on the CPU in the container. A single frame of `starter` takes about 45 seconds, so rendering all 250 frames with `mp4` takes hours; lowering `FRAMES` in the project's script produces a quicker draft.

`clean` removes only files that git ignores and does not track, so it never touches a committed file or a secret. It works from any directory and prints nothing unless something fails.

## Continuous integration

The CI runs locally only, with [act](https://github.com/nektos/act), never on GitHub:

```sh
gh act --trust-project-actrc
```

act reads `.actrc`, which runs `.github/act/ci.yml` in `aljazmc/blender-debian`. Without `--trust-project-actrc`, act ignores the container options in `.actrc`, which mount the output volume. The workflow lints the scripts with Ruff, renders frame 100 of every project, and copies the images to the `artstation-monorepo-ci` Docker volume, under `build/`.

## Naming conventions

A project's folder is `<name>` or `<theme>-<name>`, with its script `<name>.py`, whose `__version__` is a semantic version. A release is tagged `<project>-v<version>`, and its file is `<project>-<version>.zip`, the project's source code with the root exporters, under the folder `<project>-<version>/`: for example, `starter-v1.0.0` and `starter-1.0.0.zip`.

## Releases

Each project is a package of its own: it is tested, versioned and released independently, while the tooling at the root is shared. `.github/packages.sh` defines the packages, the folders with their script `<name>.py`, versioned by its `__version__`, never `build/` or `blend/`, for the local CI and the release workflow alike:

```sh
.github/packages.sh list                 # the packages
.github/packages.sh tag starter          # the release tag of one, starter-v1.0.0
.github/packages.sh unreleased           # the packages whose version has no release yet
```

`.github/workflows/publish.yml` releases on every push to `main`: each package whose version has no tag `<package>-v<version>` yet is checked in Blender without a window, its scene built and saved as `./project.sh check` does, and released on GitHub with that tag, the commits since its previous release as notes, and its source code as committed, in `<project>-<version>.zip`: its folder together with the exporters of the root and the license, so that it renders on its own. ArtStation offers no API for publishing, so the post itself is made manually. To run the same check locally at any time, use `./project.sh check`, which builds every project's scene headlessly in `aljazmc/blender-debian` in a few seconds; the local CI also renders frame 100 of each. Raising a package's version is therefore what releases it; a package that changed without a new version only produces a warning. A failed job can be rerun, as it keeps the release of its first run.

The workflow stays commented out until there is something to release, except for its `lint` job, which runs ShellCheck and Ruff on every push to `main`. To enable it, remove the `# ` at the start of the remaining lines; the header of the file lists what has to be set up before the first run.

## License

Released under the [MIT License](LICENSE).

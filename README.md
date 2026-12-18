# artstation-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Blender: 5.2](https://img.shields.io/badge/Blender-5.2-e87d0d?logo=blender&logoColor=white)](https://www.blender.org/)
[![Output: PNG · MP4 · .blend](https://img.shields.io/badge/output-PNG%20%C2%B7%20MP4%20%C2%B7%20.blend-0a7bbb)](#running-things)
[![Docker: aljazmc/blender-debian](https://img.shields.io/badge/Docker-aljazmc%2Fblender--debian-2496ed?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/blender-debian)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#ci)

Blender scenes for [ArtStation](https://www.artstation.com/), made by Python scripts: one folder a project, and three exporters at the root that turn a project into a picture, a video or a `.blend` file.

| Path | What it is |
| --- | --- |
| `<project>/<name>.py` | A project. Its folder is `<name>` or `<theme>-<name>`, e.g. `starter/starter.py`. |
| `exportpng100.py` | Renders frame 100 of a project to `build/<project>100.png`, 1920×1080, RGBA. |
| `exportmp4.py` | Renders the animation of a project to `build/<project>.mp4`, 1920×1080, H.264. |
| `saveblend.py` | Saves the scene of a project to `blend/<project>.blend`, to open it in Blender. |
| `.github/act/ci.yml` | The local CI. |

## A project

A project's script builds its scene with `bpy` and defines `load_project(target)`: it builds the scene, makes the folder `target` at the root of the repository and returns the path of the output without its extension, e.g. `build/starter`. The exporters run it with `runpy` and add the extension. Scripts are self-contained: none imports another.

A new project: copy `starter/`, a cube that turns once round in 10 seconds, to `<name>/`, rename the script to `<name>.py` and change its scene.

## Running things

Blender and Ruff run in Docker, in [`aljazmc/blender-debian`](https://hub.docker.com/r/aljazmc/blender-debian), the image of the CI, nothing is installed on the host:

```sh
./project.sh png starter      # build/starter100.png
./project.sh mp4 starter      # build/starter.mp4
./project.sh blend starter    # blend/starter.blend, to open in Blender
./project.sh lint             # lint with Ruff
./project.sh fix              # write the fixes of Ruff
./project.sh blender <args>   # any Blender command, e.g. ./project.sh blender --version
./project.sh clean [-n]       # remove build/, blend/ and the caches (-n only lists it)
./project.sh shell            # a shell in the container
```

`clean` removes only what git ignores and does not track, so never a committed file or a secret, works from whichever directory it is run, and prints nothing unless something fails.

`docker-compose.yml` runs them as the host user on the repository; `build/` and `blend/` are ignored by git. Blender renders on the CPU there: a frame of `starter` takes about 45 seconds, so `mp4` of its 250 frames takes hours; fewer `FRAMES` in the project's script make a quicker draft.

## CI

The CI is local only, run from the root with `gh act --trust-project-actrc` ([act](https://github.com/nektos/act)), never on GitHub. It reads `.actrc`; act ignores its container options, which mount the volume, without `--trust-project-actrc`. `.actrc` runs `.github/act/ci.yml` in `aljazmc/blender-debian`: it lints the scripts with Ruff, renders frame 100 of every project and copies the pictures into the `artstation-monorepo-ci` Docker volume, under `build/`.

## License

[MIT](LICENSE)

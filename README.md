# artstation-monorepo

Blender scenes for [ArtStation](https://www.artstation.com/), made by Python scripts: one folder a project, and three exporters at the root that turn a project into a picture, a video or a `.blend` file.

| Path | What it is |
| --- | --- |
| `<project>/<name>.py` | A project. Its folder is `<name>` or `<theme>-<name>`, e.g. `defaultscene/defaultscene.py`. |
| `exportpng100.py` | Renders frame 100 of a project to `build/<project>100.png`, 1920×1080, RGBA. |
| `exportmp4.py` | Renders the animation of a project to `build/<project>.mp4`, 1920×1080, H.264. |
| `saveblend.py` | Saves the scene of a project to `blend/<project>.blend`, to open it in Blender. |
| `.github/act/ci.yml` | The local CI. |

## A project

A project's script builds its scene with `bpy` and defines `load_project(target)`: it builds the scene, makes the folder `target` at the root of the repository and returns the path of the output without its extension, e.g. `build/defaultscene`. The exporters run it with `runpy` and add the extension. Scripts are self-contained: none imports another.

A new project: copy `defaultscene/` to `<name>/`, rename the script to `<name>.py` and change its scene.

## Running things

Blender runs in Docker, nothing is installed on the host:

```sh
B="docker run --rm -u $(id -u):$(id -g) -v $PWD:/w -w /w aljazmc/blender-debian:5.2.3-20261214"
$B blender -b --python-exit-code 1 -P exportpng100.py -- defaultscene   # build/defaultscene100.png
$B blender -b --python-exit-code 1 -P exportmp4.py -- defaultscene      # build/defaultscene.mp4
$B blender -b --python-exit-code 1 -P saveblend.py -- defaultscene      # blend/defaultscene.blend
$B ruff check --no-cache .                                              # lint
```

## CI

The CI is local only, run from the root with `gh act --trust-project-actrc` ([act](https://github.com/nektos/act)), never on GitHub. It reads `.actrc`; act ignores its container options, which mount the volume, without `--trust-project-actrc`. `.actrc` runs `.github/act/ci.yml` in `aljazmc/blender-debian`: it lints the scripts with Ruff, renders frame 100 of every project and copies the pictures into the `artstation-monorepo-ci` Docker volume, under `build/`.

## License

[MIT](LICENSE)

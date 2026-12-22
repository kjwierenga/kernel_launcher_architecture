# Kernel Launcher architecture model

**Live site, hosted on GitHub Pages:** <https://kjwierenga.github.io/kernel_launcher_architecture/>

`workspace.dsl` is a [C4 model](https://c4model.com) of [Kernel Launcher](https://github.com/KernelTuner/kernel_launcher) in [Structurizr DSL](https://docs.structurizr.com/dsl).

The model has these views:

- **SystemContext:** Kernel Launcher and the systems around it.
- **Containers:** the C++ library, the Python tuning tools, and the capture and wisdom files.
- **LibraryComponents:** the main components of the C++ library.
- **TunerComponents:** the components of the Python tuning tools.
- **CaptureAndTune:** how a kernel is captured, tuned, and then launched with its tuned configuration.
- **LaunchWisdomKernel:** what happens on the first launch of a `WisdomKernel`.

## Scope

The model is based on commit `f925417` of `KernelTuner/kernel_launcher`.

It was made from the public headers, the documentation, the Python tools, and the `#include` structure of the sources. Not every source file was read. Check a relationship in the code before you rely on it.

The model shows components, not single classes. Small helper classes are grouped with the component that uses them.

## Viewing

Use Structurizr Lite:

```sh
docker run -it --rm -p 8080:8080 -v "$PWD":/usr/local/structurizr structurizr/lite
```

Then open <http://localhost:8080>.

The Structurizr container runs as user 65532. Give this user write access to the folder, or the container stops with the error `Data directory is not writable`:

```sh
setfacl -m u:65532:rwx .
setfacl -d -m u:65532:rwx .
```

## Validating and exporting

```sh
docker run --rm -v "$PWD":/work -w /work structurizr/structurizr validate -workspace workspace.dsl
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD":/work -w /work structurizr/structurizr export -workspace workspace.dsl -format static -output docs
touch docs/.nojekyll
```

The static export is a site that needs no server. GitHub Pages serves the folder `docs/` on the `main` branch. The folder `docs/` is generated from `workspace.dsl`. Do not edit it by hand. Commit `workspace.dsl` and `docs/` together.

The file `docs/.nojekyll` tells GitHub Pages to serve the files as they are.

## Keeping it current

Update the model when you add or rename a module in `include/kernel_launcher/`. Also update the commit hash in the Scope section and in `workspace.dsl`.

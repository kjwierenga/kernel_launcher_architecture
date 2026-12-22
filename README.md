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

Start the viewer with Structurizr:

```sh
docker run -it --rm -u "$(id -u):$(id -g)" -e PORT=8080 -p 8080:8080 -v "$PWD":/usr/local/structurizr structurizr/structurizr:2026.05.22 local
```

Then open <http://localhost:8080>.

## Validating and exporting

```sh
docker run --rm -v "$PWD":/work -w /work structurizr/structurizr:2026.05.22 validate -workspace workspace.dsl
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD":/work -w /work structurizr/structurizr:2026.05.22 export -workspace workspace.dsl -format static -output docs
touch docs/.nojekyll
```

The static export is a site that needs no server. GitHub Pages serves the folder `docs/` on the `main` branch. The folder `docs/` is generated from `workspace.dsl`. Do not edit it by hand. Commit `workspace.dsl` and `docs/` together.

The file `docs/.nojekyll` tells GitHub Pages to serve the files as they are.

## Keeping it current

Update the model when you add or rename a module in `include/kernel_launcher/`. Also update the commit hash in the Scope section and in `workspace.dsl`.

## License

Copyright 2026 Netherlands eScience Center. The model and the documents in this repository use the [Apache License 2.0](LICENSE).

The folder `docs/` also holds files from Structurizr and from other libraries. These files keep their own licenses.

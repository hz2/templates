# templates

Project templates with one self-contained directory per language. Each flake template carries
its own build, tooling and checks, so a project can be created without inheriting this repository.

| template | use |
|---|---|
| `rust` | Library crate with a pinned toolchain, tests, linting, coverage, benchmarks, docs and release tooling |
| `python` | Small stdlib apps and CLIs with pytest and ruff checks |
| `typst` | Paper and notes templates with Ipe and native Cetz diagrams |
| `latex` | Paper and notes templates with an Ipe diagram workflow |

## Create a project

With Nix, choose one template:

```sh
nix flake new -t github:hz2/templates#rust my-crate
```

```sh
nix flake new -t github:hz2/templates#python my-app
```

```sh
nix flake new -t github:hz2/templates#typst my-paper
```

```sh
nix flake new -t github:hz2/templates#latex my-paper
```

For the Rust template, rename the crate and initialize its files:

```sh
cd my-crate
sh init.sh my-crate
git init && git add -A
nix flake check -L
```

For the Python template, rename the project and run its checks:

```sh
cd my-app
sh init.sh my-app
git init && git add -A
nix flake check -L
```

For Typst and LaTeX projects, enter the dev shell and build either the paper or notes entrypoint:

```sh
cd my-paper
nix develop
make build
make notes
```

Every template's gate is `nix flake check`; for Typst and LaTeX it builds both PDFs in the
sandbox, offline. See each template's README for its tools, output files, and diagram workflow.

## Develop a template

Each directory is independently instantiable with `nix flake new -t .#<name> <directory>`.
Keep changes and language-specific dependencies inside that directory. Register new templates
in the root `flake.nix` and document them in this table. Before merging, run the gate on one of
our machines; there is no hosted CI:

```sh
bash scripts/check.sh            # every template
bash scripts/check.sh typst      # one template
```

The original Rust, Typst and LaTeX repository histories are preserved as merge parents.

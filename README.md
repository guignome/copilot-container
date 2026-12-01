# GitHub Copilot CLI Container

A minimal container image that packages the stable [GitHub Copilot CLI](https://github.com/github/copilot) on top of Red Hat UBI 10.

## Requirements

- [Podman](https://podman.io/) (or Docker)
- Node.js is installed inside the image — no local Node.js needed

## Usage

### Build the image

```sh
make build
```

This builds the image tagged `github-copilot-cli:latest`.

### Run the CLI

```sh
# Show help
podman run --rm github-copilot-cli:latest copilot --help

# Show version
podman run --rm github-copilot-cli:latest copilot --version

# Start an interactive session
podman run --rm -it github-copilot-cli:latest copilot
```

### Run a one-off prompt

```sh
podman run --rm github-copilot-cli:latest copilot -p "Explain what a Containerfile is"
```

## Makefile targets

| Target    | Description                                        |
| --------- | -------------------------------------------------- |
| `build`   | Build the container image                          |
| `test`    | Build, then verify `copilot --version` and `--help` |
| `all`     | Run `build` and `test` (default)                   |
| `clean`   | Remove the built image                             |

## How it works

The `Containerfile`:

1. Starts from `registry.access.redhat.com/ubi10/ubi:latest`
2. Installs Node.js via the UBI 10 `nodejs` package
3. Installs the stable `@github/copilot` package globally with npm
4. Verifies the `copilot` binary is available
5. Defaults to `copilot --help` when run without arguments
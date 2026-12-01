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

### Use a local model

The image defaults to an OpenAI-compatible endpoint at
`http://host.containers.internal:1234/v1`, with `local-model` as the model ID.
Set the provider values in your host environment to match your model server;
the runner forwards any values you set and mounts the current directory as the
CLI workspace:

```sh
export COPILOT_PROVIDER_BASE_URL=http://host.containers.internal:8000/v1
export COPILOT_PROVIDER_MODEL_ID=my-model
export COPILOT_PROVIDER_WIRE_MODEL=my-model
export COPILOT_MODEL=my-model
export COPILOT_PROVIDER_API_KEY=your-local-api-key

./copilot-cli-container.sh
```

Omit `COPILOT_PROVIDER_API_KEY` if your server does not require authentication.
Do not put real API keys in the `Containerfile`; supply them through the host
environment or another secret manager. To use Docker instead of Podman, set
`CONTAINER_ENGINE=docker`. Pass CLI arguments through the script, for example:
`./copilot-cli-container.sh --model my-model`.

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
4. Sets default OpenAI-compatible local provider settings, which can be overridden at runtime
5. Verifies the `copilot` binary is available
6. Defaults to `copilot --help` when run without arguments
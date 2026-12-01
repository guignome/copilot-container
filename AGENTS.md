# Agent Instructions

Minimal container image packaging the stable GitHub Copilot CLI on UBI 10. See [README.md](README.md) for user-facing build/run docs — don't duplicate it here.

## Build & test

- `make build` — build the image (`github-copilot-cli:latest`) with podman
- `make test` — build, then verify `copilot --version` and `copilot --help` run in the image
- `make clean` — remove the image
- Always run `make test` after changing the `Containerfile` or `Makefile`.

## Critical conventions

- **Use the stable npm package `@github/copilot`** in the `Containerfile`. The experimental `@githubnext/github-copilot-cli` package installs a binary named `github-copilot-cli`, **not** `copilot`, which breaks the `RUN copilot --version` verification step.
- **Never put API keys or secrets in the `Containerfile` or image.** Provider credentials are supplied at runtime via environment variables only.
- **Keep the env-var contract in sync.** The `Containerfile` `ENV` block and the forwarding loop in `copilot-cli-container.sh` list the same `COPILOT_PROVIDER_*` / `COPILOT_MODEL` variables. When adding or renaming one, update both files.
- **Podman vs Docker differences are intentional** in `copilot-cli-container.sh`: podman mounts use the `:Z` SELinux label; Docker needs `--add-host host.containers.internal:host-gateway` for the default `host.containers.internal` base URL to resolve. Don't "simplify" these away.
- The default provider base URL (`http://host.containers.internal:1234/v1`) is a placeholder for a local model server — it is expected to be overridden at runtime.

## CI

`.github/workflows/build-and-push.yml` builds on push to `main` and publishes to GHCR as `ghcr.io/guignome/copilot-container` (tags: `latest`, branch, `sha-*`). Note the CI image name differs from the local `github-copilot-cli:latest` tag — that's expected.
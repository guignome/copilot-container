#!/usr/bin/env bash
set -euo pipefail

container_engine="${CONTAINER_ENGINE:-podman}"
image="${COPILOT_CONTAINER_IMAGE:-github-copilot-cli:latest}"

if ! command -v "$container_engine" >/dev/null 2>&1; then
    printf 'Container engine not found: %s\n' "$container_engine" >&2
    exit 127
fi

engine_name="$(basename "$container_engine")"
host_args=()
if [[ "$engine_name" == "podman" ]]; then
    workspace_mount="$PWD:/workspace:Z"
    ca_mount="/etc/pki/tls/certs/ca-bundle.crt:/etc/pki/tls/certs/ca-bundle.crt:Z"
else
    workspace_mount="$PWD:/workspace"
    ca_mount="/etc/pki/tls/certs/ca-bundle.crt:/etc/pki/tls/certs/ca-bundle.crt"
fi
if [[ "$engine_name" == "docker" ]]; then
    host_args+=(--add-host host.containers.internal:host-gateway)
fi

terminal_args=()
if [[ -t 0 && -t 1 ]]; then
    terminal_args=(-it)
elif [[ ! -t 0 ]]; then
    terminal_args=(-i)
fi

env_args=()
for variable in \
    COPILOT_PROVIDER_TYPE \
    COPILOT_PROVIDER_BASE_URL \
    COPILOT_PROVIDER_API_KEY \
    COPILOT_PROVIDER_MODEL_ID \
    COPILOT_PROVIDER_WIRE_MODEL \
    COPILOT_PROVIDER_WIRE_API \
    COPILOT_PROVIDER_MAX_PROMPT_TOKENS \
    COPILOT_PROVIDER_MAX_OUTPUT_TOKENS \
    COPILOT_MODEL \
    SSL_CERT_FILE
do
    if printenv "$variable" >/dev/null; then
        env_args+=(--env "$variable")
    fi
done

exec "$container_engine" run --rm "${terminal_args[@]}" \
    --volume "$workspace_mount" \
    --volume "$ca_mount" \
    --workdir /workspace \
    "${host_args[@]}" \
    "${env_args[@]}" \
    "$image" copilot "$@"

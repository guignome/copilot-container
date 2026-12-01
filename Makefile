.PHONY: all build test clean

IMAGE_NAME := github-copilot-cli
IMAGE_TAG := latest
IMAGE_FULL := $(IMAGE_NAME):$(IMAGE_TAG)

all: build test

build:
	@echo "Building container image $(IMAGE_FULL)..."
	podman build -t $(IMAGE_FULL) .
	@echo "Build completed."

test: build
	@echo "Testing container image $(IMAGE_FULL)..."
	@podman run --rm $(IMAGE_FULL) copilot --version
	@echo "Version check passed."
	@podman run --rm $(IMAGE_FULL) copilot --help | head -5
	@echo "Help check passed."

clean:
	@echo "Removing container image $(IMAGE_FULL)..."
	podman rmi -f $(IMAGE_FULL) 2>/dev/null || true
	@echo "Cleanup completed."
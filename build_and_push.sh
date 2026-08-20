#!/usr/bin/env bash
set -e

if [ -z "$PROJECT_ID" ]; then
  echo "Error: PROJECT_ID environment variable is not set."
  exit 1
fi

LOCATION=${LOCATION:-us-central1}
PREFIX=${PREFIX:-cm-sandbox-repo}
REPO_NAME="${PREFIX}-repo"
IMAGE_NAME="${LOCATION}-docker.pkg.dev/${PROJECT_ID}/${REPO_NAME}/codemender-worker:latest"

# Detect container runtime (podman or docker)
CONTAINER_CLI="${CONTAINER_CLI:-$(command -v podman || command -v docker)}"

if [ -z "$CONTAINER_CLI" ]; then
  echo "Error: Neither podman nor docker was found in PATH."
  exit 1
fi

CLI_NAME="$(basename "${CONTAINER_CLI}")"
echo "Using container tool: ${CLI_NAME} (${CONTAINER_CLI})"

echo "Authenticating ${CLI_NAME} to Artifact Registry (${LOCATION}-docker.pkg.dev)..."
if [ "${CLI_NAME}" = "podman" ]; then
  export REGISTRY_AUTH_FILE="${XDG_RUNTIME_DIR:-/tmp}/containers-auth-${USER:-user}.json"
  gcloud auth print-access-token | "${CONTAINER_CLI}" login -u oauth2accesstoken --password-stdin "https://${LOCATION}-docker.pkg.dev"
else
  gcloud auth configure-docker "${LOCATION}-docker.pkg.dev" --quiet
fi

echo "Building container image..."
"${CONTAINER_CLI}" build -t "${IMAGE_NAME}" .

echo "Pushing container image to Artifact Registry..."
"${CONTAINER_CLI}" push "${IMAGE_NAME}"

echo "Successfully built and pushed ${IMAGE_NAME}"

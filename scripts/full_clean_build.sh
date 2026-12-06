#!/usr/bin/env bash
PROJECT_PATH="$(pwd)"
BUILD_LOG_PATH="/tmp/_mydevcontainer_build.log"
DEVCONTAINER_CMD=(devcontainer-insiders exec --workspace-folder "$PROJECT_PATH" -- direnv exec . just)

echo "Running a full clean firmware build..."

if ! command -v limactl >/dev/null 2>&1; then
    echo "limactl is not installed or is not on PATH. Exiting."
    exit 1
fi

if ! LIMA_STATUS="$(limactl list docker --format '{{.Status}}')"; then
    echo "Failed to check Lima instance 'docker'. Exiting."
    exit 1
fi

if [ "$LIMA_STATUS" != "Running" ]; then
    echo "Lima instance 'docker' is not running (status: ${LIMA_STATUS:-not found}). Starting it..."
    limactl start docker
    LIMA_EXIT_CODE=$?

    if [ "$LIMA_EXIT_CODE" -ne 0 ]; then
        echo "Failed to start Lima instance 'docker'. Exiting."
        exit "$LIMA_EXIT_CODE"
    fi
fi

rm -f "$BUILD_LOG_PATH"

if ! RUNNING="$(docker ps --filter "label=devcontainer.local_folder=$PROJECT_PATH" --quiet)"; then
    echo "Failed to query Docker for the devcontainer. Exiting."
    exit 1
fi

if [ -n "$RUNNING" ]; then
    echo "Devcontainer is already running, cleaning and reinitializing before building the firmware..."
else
    echo "Devcontainer is not running. Starting it..."

    UP_OUTPUT="$(devcontainer-insiders up --workspace-folder "$PROJECT_PATH" --log-level=debug 2>&1)"
    UP_EXIT_CODE=$?

    if [ "$UP_EXIT_CODE" -ne 0 ]; then
        echo "Failed to start the devcontainer. Exiting."
        echo "$UP_OUTPUT"
        exit "$UP_EXIT_CODE"
    fi
fi

"${DEVCONTAINER_CMD[@]}" clean-all &&
    "${DEVCONTAINER_CMD[@]}" init &&
    "${DEVCONTAINER_CMD[@]}" build all
SCRIPT_EXIT_CODE=$?

printf "\n\n"

if [ "$SCRIPT_EXIT_CODE" -ne 0 ]; then
    echo "Build failed..."

    if [ -f "$BUILD_LOG_PATH" ]; then
        cat "$BUILD_LOG_PATH"
        echo
        echo "Above is the build log, which can be found at $BUILD_LOG_PATH"
    else
        echo "No build log found at $BUILD_LOG_PATH"
    fi

    exit 1
fi

echo "💚 Build passed!"
exit 0

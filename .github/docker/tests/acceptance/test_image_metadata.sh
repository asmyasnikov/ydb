#!/usr/bin/env bash

test_image_metadata() {
    local actual_revision
    local actual_architecture
    local cli_help

    scenario "image metadata and packaged binaries"
    actual_revision=$(docker image inspect --format '{{index .Config.Labels "ydb.revision"}}' "$IMAGE")
    actual_architecture=$(docker image inspect --format '{{.Architecture}}' "$IMAGE")
    [[ "$actual_revision" == "$EXPECTED_REVISION" ]]
    if [[ "$actual_architecture" != "$EXPECTED_ARCH" ]]; then
        printf 'Expected %s image, got %s\n' "$EXPECTED_ARCH" "$actual_architecture" >&2
        return 1
    fi
    docker run --rm --pull never --platform "linux/${EXPECTED_ARCH}" --entrypoint bash "$IMAGE" \
        -c 'test -x /ydbd && test -x /ydb && test -x /local_ydb && test -r /initialize_local_ydb && test -r /health_check'
    cli_help=$(
        docker run --rm --pull never --platform "linux/${EXPECTED_ARCH}" --network none --entrypoint ydb "$IMAGE" \
            -e localhost -d /local scheme ls --help 2>&1
    )
    grep -Fq 'ydbd client' <<<"$cli_help"
}

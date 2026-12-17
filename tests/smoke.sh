#!/bin/sh
set -eu

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    echo "Usage: sh tests/smoke.sh IMAGE" >&2
    exit 2
fi

image=$1
docker_cmd=${DOCKER:-docker}

run() {
    "$docker_cmd" run --rm --interactive --network none --cap-drop ALL \
        --security-opt no-new-privileges -- "$image" "$@"
}

run
run magick -version

run sh -es <<'CONTAINER'
dir=$(mktemp -d)
convert -size 4x3 xc:red "$dir/source.png"

for format in png jpeg tiff webp; do
    magick "$dir/source.png" -resize '2x2!' "$dir/result.$format"
    actual=$(identify -format '%m %wx%h' "$dir/result.$format")
    expected="$(printf '%s' "$format" | tr '[:lower:]' '[:upper:]') 2x2"
    if [ "$actual" != "$expected" ]; then
        printf 'Expected %s; got %s\n' "$expected" "$actual" >&2
        exit 1
    fi
    printf '%s\n' "$actual"
done
CONTAINER

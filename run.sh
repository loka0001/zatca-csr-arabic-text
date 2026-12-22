#!/bin/sh
# One command: build, generate and read the requests before and after the fix, compare with expected/. Needs only Docker.
set -eu
cd "$(dirname "$0")"
docker build -q -t zatca-csr-arabic-text . > /dev/null
exec docker run --rm --network none zatca-csr-arabic-text

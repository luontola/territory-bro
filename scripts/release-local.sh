#!/bin/bash
set -euo pipefail
#: ${1:? Usage: $0 RELEASE_VERSION}
DEFAULT_TAG=$(date +%Y-%m-%d)
TAG="${1:-$DEFAULT_TAG}"
echo TAG="$TAG"
set -x

# check the login sessions before any mutations
docker login
git push --dry-run origin "HEAD:refs/tags/$TAG"

RELEASE_VERSION="$TAG" ./scripts/build.sh

docker tag "luontola/territory-bro:latest" "luontola/territory-bro:$TAG"
docker push "luontola/territory-bro:$TAG"
docker push "luontola/territory-bro:latest"

git tag "$TAG"
git push origin "$TAG"

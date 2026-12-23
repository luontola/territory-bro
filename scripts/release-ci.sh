#!/bin/bash
set -euo pipefail
#: ${1:? Usage: $0 RELEASE_VERSION}
DEFAULT_TAG=$(date +%Y-%m-%d)
TAG="${1:-$DEFAULT_TAG}"
echo TAG="$TAG"

(
  set -x
  docker pull "luontola/territory-bro:ci"
)

echo
echo "==== Inspecting the latest CI build's commit ===="
GIT_COMMIT=$(docker inspect "luontola/territory-bro:ci" | jq -r '.[0].Config.Env[] | select(startswith("GIT_COMMIT=")) | split("=")[1]')
(
  set -x
  git log -1 "$GIT_COMMIT"
)

echo
echo "==== Checking Docker Hub access ===="
(
  set -x
  docker login
)

echo
echo "==== Checking GitHub access ===="
(
  set -x
  git push --dry-run origin "$GIT_COMMIT:refs/tags/$TAG"
)

echo
echo "================================================================================================="
echo "    Ready to create release $TAG out of commit $GIT_COMMIT"
echo "================================================================================================="
read -p "Press Enter to continue..."
set -x

docker build \
  -t "luontola/territory-bro:latest" \
  --build-arg="RELEASE_VERSION=$TAG" \
  --platform=linux/amd64 \
  - <<EOF
FROM luontola/territory-bro:ci
ARG RELEASE_VERSION
ENV RELEASE_VERSION=\$RELEASE_VERSION
EOF

docker tag "luontola/territory-bro:latest" "luontola/territory-bro:$TAG"
docker push "luontola/territory-bro:$TAG"
docker push "luontola/territory-bro:latest"

git tag "$TAG" "$GIT_COMMIT"
git push origin "$TAG"

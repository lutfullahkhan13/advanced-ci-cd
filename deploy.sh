#!/bin/bash
set -e

IMAGE="lutfullahkhan13/advanced-ci-cd:latest"
CONTAINER="advanced-production"

docker pull "$IMAGE"
DIGEST=$(docker image inspect "$IMAGE" --format '{{index .RepoDigests 0}}')

echo "$DIGEST"
if ! docker container inspect "$CONTAINER" >/dev/null 2>&1; then
    echo "Container not found"
    exit 1
fi
CURRENT=$(docker inspect --format '{{.Image}}' "$CONTAINER")
NEW=$(docker image inspect --format '{{.Id}}' "$DIGEST")

if [ "$CURRENT" = "$NEW" ] && curl -fsS http://127.0.0.1:8092 >/dev/null; then
    echo "Already up to date"
    exit 0
fi
docker image tag "$CURRENT" advanced-ci-cd:rollback
docker stop "$CONTAINER"
docker rm "$CONTAINER"

if docker run -d \
  --name "$CONTAINER" \
  -p 127.0.0.1:8092:5000 \
  --restart unless-stopped \
  "$DIGEST"; then
echo "Container started"
else
    echo "Container startup failed"
fi
sleep 5

if curl -fsS --max-time 5 http://127.0.0.1:8092; then
    echo "Deployment successful"
    exit 0
fi

echo "Deployment failed"
echo "Starting rollback"
docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

docker run -d \
  --name "$CONTAINER" \
  -p 127.0.0.1:8092:5000 \
  --restart unless-stopped \
  "$CURRENT"
sleep 5

if curl -fsS --max-time 5 http://127.0.0.1:8092; then
    echo "Rollback successful"
else
    echo "Rollback failed"
fi

exit 1

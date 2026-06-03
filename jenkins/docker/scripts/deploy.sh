#!/bin/bash

set -e

echo "Removing old container..."

docker rm -f demo-container || true

echo "Starting new container..."

# docker run -d \
# --name demo-container \
# -p 8081:8080 \
# demo-app:${BUILD_NUMBER}

docker run -d \
--name demo-container \
-p 8081:8080 \
demo-app:docker

echo "Deployment successful"
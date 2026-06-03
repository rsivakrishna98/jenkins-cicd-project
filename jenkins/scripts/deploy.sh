#!/bin/bash

set -e

echo "Removing old container..."

docker rm -f demo-container || true

echo "Starting new container..."

docker run -d \
--name demo-container \
-p 8081:8080 \
demo-app:${BUILD_NUMBER}

echo "Deployment successful"
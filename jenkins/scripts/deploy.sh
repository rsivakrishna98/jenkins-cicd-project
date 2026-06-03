#!/bin/bash

set -e

docker rm -f demo-container || true

docker run -d \
--name demo-container \
-p 8080:8080 \
demo-app:${BUILD_NUMBER}
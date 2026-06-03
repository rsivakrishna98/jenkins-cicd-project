#!/bin/bash

set -e

cd app

# docker build -t demo-app:${BUILD_NUMBER} .
docker build -t demo-app:docker .
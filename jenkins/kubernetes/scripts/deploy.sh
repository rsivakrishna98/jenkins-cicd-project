#!/bin/bash

set -e

echo "Loading image into Minikube"

minikube image load demo-app:${BUILD_NUMBER}

echo "Updating deployment"

kubectl set image deployment/demo-app \
demo-app=demo-app:${BUILD_NUMBER} \
-n demo

echo "Waiting for rollout"

kubectl rollout status deployment/demo-app -n demo
# Jenkins CI/CD Project - Docker & Kubernetes

## Project Overview

This project demonstrates an end-to-end CI/CD implementation using Jenkins, Maven, Docker, Kubernetes (Minikube), and Spring Boot.

The objective of this project is to automate the complete software delivery lifecycle, including application build, testing, containerization, infrastructure provisioning, and deployment.

The project contains three independent Jenkins pipelines:

1. Docker CI/CD Pipeline
2. Kubernetes Bootstrap Pipeline
3. Kubernetes Application Deployment Pipeline

---

# Technology Stack

## Application

* Java 17
* Spring Boot 3
* Maven

## CI/CD

* Jenkins

## Containerization

* Docker

## Container Orchestration

* Kubernetes
* Minikube
* kubectl

## Source Control

* Git
* GitHub

---

# Architecture

## Docker Deployment Flow

```text
Developer
    |
    v
Git Repository
    |
    v
Jenkins
    |
    +--> Build
    |
    +--> Test
    |
    +--> Docker Build
    |
    +--> Docker Run
    |
    v
Docker Container
```

---

## Kubernetes Deployment Flow

```text
Developer
    |
    v
Git Repository
    |
    v
Jenkins
    |
    +--> Build
    |
    +--> Test
    |
    +--> Docker Build
    |
    +--> Minikube Image Load
    |
    +--> Rolling Update
    |
    v
Kubernetes Deployment
    |
    v
ReplicaSet
    |
    v
Pods
    |
    v
Service
```

---

# Project Structure

```text
jenkins-cicd-project/
│
├── app/
│   ├── Dockerfile
│   ├── pom.xml
│   └── src/
│
├── kubernetes/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   └── service.yaml
│
├── jenkins/
│   ├── docker/
│   │   ├── Jenkinsfile
│   │   └── scripts/
│   │
│   ├── k8s-bootstrap/
│   │   ├── Jenkinsfile
│   │   └── scripts/
│   │
│   └── kubernetes/
│       ├── Jenkinsfile
│       └── scripts/
│
├── sonar/
└── README.md
```

---

# Environment Setup

The project was built and tested on:

```text
Ubuntu 22.04
Java 17
Maven 3.x
Docker 29.x
Jenkins LTS
Minikube
kubectl
Git
```

Verify installation:

```bash
java -version

mvn -version

docker --version

minikube version

kubectl version --client
```

---

# Spring Boot Application

## Application Endpoints

### Home Endpoint

```bash
curl http://localhost:8081
```

Response:

```text
Hello from Jenkins CI/CD Project
```

### Health Endpoint

```bash
curl http://localhost:8081/health
```

Response:

```text
Application is Healthy
```

---

# Jenkins Pipelines

## 1. Docker CI/CD Pipeline

### Pipeline Name

```text
springboot-docker-cicd
```

### Purpose

Build, test, containerize, and deploy the application using Docker.

### Pipeline Stages

```text
Build
|
Test
|
Docker Build
|
Docker Deploy
```

### Flow

```text
Git
 ↓
Jenkins
 ↓
Maven Build
 ↓
Unit Tests
 ↓
Docker Image Build
 ↓
Container Deployment
```

### Verification

```bash
docker ps

curl http://localhost:8081

curl http://localhost:8081/health
```

---

## 2. Kubernetes Bootstrap Pipeline

### Pipeline Name

```text
k8s-bootstrap
```

### Purpose

Provision Kubernetes infrastructure resources.

### Resources Created

* Namespace
* Deployment
* Service

### Pipeline Stages

```text
Bootstrap Kubernetes
```

### Commands Executed

```bash
kubectl apply -f kubernetes/namespace.yaml

kubectl apply -f kubernetes/deployment.yaml

kubectl apply -f kubernetes/service.yaml
```

### Verification

```bash
kubectl get all -n demo
```

---

## 3. Kubernetes Application Deployment Pipeline

### Pipeline Name

```text
springboot-k8s-cicd
```

### Purpose

Deploy new application versions without recreating infrastructure.

### Pipeline Stages

```text
Build
|
Test
|
Docker Build
|
Minikube Image Load
|
Rolling Update
```

### Commands Executed

```bash
minikube image load demo-app:${BUILD_NUMBER}

kubectl set image deployment/demo-app \
demo-app=demo-app:${BUILD_NUMBER} \
-n demo

kubectl rollout status deployment/demo-app \
-n demo
```

### Flow

```text
Git Push
 ↓
Jenkins
 ↓
Build
 ↓
Test
 ↓
Docker Build
 ↓
Image Load
 ↓
Rolling Deployment
```

### Verification

```bash
kubectl rollout status deployment/demo-app -n demo

kubectl rollout history deployment/demo-app -n demo

kubectl get pods -n demo
```

---

# Kubernetes Resources

## Namespace

```text
demo
```

## Deployment

```text
demo-app
```

### Replicas

```text
2
```

### Deployment Strategy

```text
Rolling Update
```

## Service

```text
demo-service
```

### Type

```text
NodePort
```

---

# Verification Steps

## Verify Docker Deployment

```bash
docker ps

curl http://localhost:8081

curl http://localhost:8081/health
```

---

## Verify Kubernetes Resources

```bash
kubectl get ns

kubectl get all -n demo

kubectl get pods -n demo
```

---

## Verify Application Access

```bash
minikube service demo-service -n demo --url
```

Example:

```text
http://192.168.49.2:31152
```

Test Application:

```bash
curl $(minikube service demo-service -n demo --url)

curl $(minikube service demo-service -n demo --url)/health
```

---

## Verify Rollouts

```bash
kubectl rollout status deployment/demo-app -n demo

kubectl rollout history deployment/demo-app -n demo
```

Watch Pods:

```bash
kubectl get pods -n demo -w
```

---

# Troubleshooting & Challenges

## Issue 1: Docker Port Conflict

### Error

```text
failed to bind host port 0.0.0.0:8080
address already in use
```

### Root Cause

Jenkins was already listening on port 8080.

### Verification

```bash
sudo lsof -i :8080
```

### Resolution

Application container was exposed on port 8081.

```bash
docker run -d \
--name demo-container \
-p 8081:8080 \
demo-app:3
```

---

## Issue 2: Minikube Docker Environment Problem

### Error

```text
failed to resolve source metadata
```

### Root Cause

Docker daemon context was switched to Minikube.

### Resolution

```bash
eval $(minikube docker-env -u)
```

Built image locally and loaded it into Minikube.

```bash
minikube image load demo-app:3
```

---

## Issue 3: Jenkins Kubernetes Authentication Failure

### Error

```text
Authentication required
failed to download openapi
```

### Root Cause

Jenkins user did not have Kubernetes configuration.

### Resolution

Copied kubeconfig to Jenkins.

```bash
sudo mkdir -p /var/lib/jenkins/.kube

sudo cp ~/.kube/config \
/var/lib/jenkins/.kube/config

sudo chown -R jenkins:jenkins \
/var/lib/jenkins/.kube
```

---

## Issue 4: Minikube Permission Denied

### Error

```text
permission denied
/home/siva/.minikube/machines/minikube/id_rsa
```

### Root Cause

Minikube machine directory permissions prevented Jenkins access.

### Resolution

```bash
chmod 755 ~/.minikube/machines/minikube
```

Verification:

```bash
sudo su - jenkins

minikube status
```

---

# Lessons Learned

1. Jenkins and application containers should not share the same host port.
2. Jenkins requires Kubernetes credentials to interact with clusters.
3. Minikube image loading is useful when working without a remote container registry.
4. Rolling updates enable zero-downtime deployments.
5. Separating infrastructure pipelines from application deployment pipelines improves maintainability.
6. Linux file permissions are critical for automation platforms such as Jenkins.
7. Kubernetes deployments should be managed independently from application builds.
8. CI/CD pipelines should be modular and reusable.

---

# Skills Demonstrated

* Jenkins Pipeline Development
* Maven Build Automation
* Unit Testing
* Docker Image Creation
* Docker Container Deployment
* Kubernetes Deployments
* Namespace Management
* Services and Networking
* ReplicaSets
* Rolling Updates
* Minikube Administration
* Linux Troubleshooting
* CI/CD Automation
* DevOps Best Practices

---

# Future Enhancements

* SonarQube Integration
* GitHub Webhooks
* Docker Hub Integration
* Helm Charts
* Prometheus Monitoring
* Grafana Dashboards
* ArgoCD
* Terraform
* AWS EKS Deployment
* GitOps Implementation

---

# Author

Sivakrishna R

DevOps Engineer

Project Type: Hands-on Learning & Portfolio Project

Status: Completed


```
```



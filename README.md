# AWSCICD

# CI/CD Pipeline – Jenkins + ECR + Argo CD + EKS


![Dashboard view](assets/PipeLine.png)

This repository describes the CI/CD pipeline for our microservice deployment on AWS EKS using Jenkins, Amazon ECR, and Argo CD.

## Overview

The pipeline automates the process of:
1. Building and testing the microservice.
2. Containerizing it with Docker.
3. Pushing the image to Amazon ECR.
4. Updating Kubernetes manifests in a GitOps repo.
5. Argo CD syncing changes to the EKS cluster.

## Flow Diagram


Developer
└─(1) git push ─────────────► Git (repo: app)

└─(2) webhook ─────► Jenkins (EC2)

├─(3) build & test

├─(4) docker build:tag (SHA)

├─(5) push image ─────► Amazon ECR

└─(6) update image tag in GitOps repo

Git (repo: manifests)

└─(7) push manifests ───────► Argo CD (in EKS)

└─(8) sync/apply ───► Amazon EKS

└─(9) rollout Deploy/Service/Ingress

└─(10) app exposed via LB → Users




## Components

- **Jenkins (EC2)** – Handles build, test, Docker image creation, and pushes to ECR.
- **Amazon ECR** – Stores built Docker images.
- **GitOps Repo** – Holds Kubernetes manifests with image references.
- **Argo CD** – Monitors GitOps repo and syncs changes to EKS.
- **Amazon EKS** – Hosts microservices with auto-scaling and load balancing.

## How it Works

1. Developer pushes code to the **application repository**.
2. Git webhook triggers Jenkins build.
3. Jenkins builds and tests the application.
4. Docker image is built and tagged with commit SHA.
5. Image is pushed to **Amazon ECR**.
6. Jenkins updates Kubernetes manifests in **GitOps repository** with the new image tag.
7. Argo CD detects changes in GitOps repo and applies them to EKS.
8. Kubernetes rolls out updated pods.
9. Service/Ingress exposes the new version to users.

![Trading Flow](assets/ArgoCD.png)
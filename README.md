Wisecow DevOps Assessment — Containerization, Kubernetes (TLS), CI/CD & Monitoring

This repository contains the complete solution for the Accuknox DevOps Trainee Practical Assessment, covering:
1. Problem Statement 1: Containerizing the Wisecow application, deploying it on Kubernetes with NGINX Ingress and TLS encryption, and automating builds and manifest validation via GitHub Actions.
2. Problem Statement 2: Linux system health monitoring and application uptime checking scripts.

Repository Structure

ಕೋಡ್ ತೋರಿಸು
ಡಯಾಗ್ರಾಂ SVG ಅನ್ನು ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ

Problem Statement 1: Docker, Kubernetes (TLS) & CI/CD


1. Containerization (Docker)

The application is packaged using an ubuntu:22.04 base image with fortune-mod, cowsay, and netcat-openbsd installed, exposing port 4499.
• Docker Hub Image: skc26/wisecow:latest
bash
# Build and run locally
docker build -t skc26/wisecow:latest .
docker run -d -p 4499:4499 --name wisecow-app skc26/wisecow:latest
curl http://localhost:4499
ಕೋಡ್ ಅನ್ನು ಎಚ್ಚರಿಕೆಯಿಂದ ಬಳಸಿ.

2. Kubernetes Deployment & TLS Configuration

The application runs on Kubernetes (tested on Minikube with NGINX Ingress enabled) behind a self-signed TLS certificate (wisecow-tls) for the host wisecow.local.
bash
# Start cluster and enable NGINX Ingress
minikube start --driver=docker
minikube addons enable ingress

# Generate self-signed TLS certificate and create Kubernetes TLS Secret
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt -subj "/CN=wisecow.local/O=wisecow"
kubectl create secret tls wisecow-tls --key tls.key --cert tls.crt
rm tls.key tls.crt

# Deploy manifests
kubectl apply -f k8s/
kubectl get pods,svc,ingress

# Map local DNS and verify HTTPS/TLS access
echo "$(minikube ip) wisecow.local" | sudo tee -a /etc/hosts
curl -vk https://wisecow.local
ಕೋಡ್ ಅನ್ನು ಎಚ್ಚರಿಕೆಯಿಂದ ಬಳಸಿ.

3. CI/CD Pipeline (GitHub Actions)

Every push to the main branch automatically triggers .github/workflows/ci-cd.yml:
• build-and-push: Authenticates with Docker Hub using repository secrets (DOCKER_USERNAME and DOCKER_PASSWORD), builds the Docker image, and pushes skc26/wisecow:latest.
• validate-k8s-manifests: Validates all Kubernetes YAML manifests in k8s/ against official Kubernetes schemas using kubeconform.

Problem Statement 2: Monitoring & Automation Scripts


1. System Health Monitoring Script (scripts/system_health.sh)

Monitors CPU usage, memory utilization, root disk usage, and active process count. Logs an ALERT to system_health.log and standard output whenever any metric exceeds the 80% threshold.
bash
chmod +x scripts/system_health.sh
./scripts/system_health.sh
ಕೋಡ್ ಅನ್ನು ಎಚ್ಚರಿಕೆಯಿಂದ ಬಳಸಿ.

2. Application Health Checker (scripts/app_health_checker.py)

Sends an HTTP/HTTPS GET request to the target application URL (defaulting to https://wisecow.local) and reports UP for 2xx responses or DOWN for errors/timeouts.
bash
python3 scripts/app_health_checker.py https://wisecow.local
ಕೋಡ್ ಅನ್ನು ಎಚ್ಚರಿಕೆಯಿಂದ ಬಳಸಿ.

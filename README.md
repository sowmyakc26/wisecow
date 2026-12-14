Wisecow DevOps Assessment — Containerization, Kubernetes (TLS), CI/CD & Monitoring

This repository contains the complete solution for the Accuknox DevOps Trainee Practical Assessment, covering:
1. Problem Statement 1: Containerizing the Wisecow application, deploying it on Kubernetes with NGINX Ingress and TLS encryption, and automating builds and manifest validation via GitHub Actions.
2. Problem Statement 2: Linux system health monitoring and application uptime checking scripts.


Problem Statement 1: Docker, Kubernetes (TLS) & CI/CD


1. Containerization (Docker)

The application is packaged using an ubuntu:22.04 base image with fortune-mod, cowsay, and netcat-openbsd installed, exposing port 4499.
• Docker Hub Image: skc26/wisecow:latest
# Build and run locally
docker build -t skc26/wisecow:latest .
docker run -d -p 4499:4499 --name wisecow-app skc26/wisecow:latest
curl http://localhost:4499


2. Kubernetes Deployment & TLS Configuration

The application runs on Kubernetes (tested on Minikube with NGINX Ingress enabled) behind a self-signed TLS certificate (wisecow-tls) for the host wisecow.local.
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


3. CI/CD Pipeline (GitHub Actions)

Every push to the main branch automatically triggers .github/workflows/ci-cd.yml:
• build-and-push: Authenticates with Docker Hub using repository secrets (DOCKER_USERNAME and DOCKER_PASSWORD), builds the Docker image, and pushes skc26/wisecow:latest.
• validate-k8s-manifests: Validates all Kubernetes YAML manifests in k8s/ against official Kubernetes schemas using kubeconform.



Problem Statement 2: Monitoring & Automation Scripts


1. System Health Monitoring Script (scripts/system_health.sh)

Monitors CPU usage, memory utilization, root disk usage, and active process count. Logs an ALERT to system_health.log and standard output whenever any metric exceeds the 80% threshold.
chmod +x scripts/system_health.sh
./scripts/system_health.sh



2. Application Health Checker (scripts/app_health_checker.py)

Sends an HTTP/HTTPS GET request to the target application URL (defaulting to https://wisecow.local) and reports UP for 2xx responses or DOWN for errors/timeouts.
python3 scripts/app_health_checker.py https://wisecow.local



SCREENSHOTS FOR VERIFICATION

<img width="1364" height="662" alt="is it forked" src="https://github.com/user-attachments/assets/dd0749e6-fe42-4a6a-92f5-3811cbcec381" />



<img width="643" height="382" alt="i guess cloning done" src="https://github.com/user-attachments/assets/1311145d-4617-4604-b2cf-af0b98bee13c" />



<img width="1339" height="583" alt="screenshot1" src="https://github.com/user-attachments/assets/72178867-5380-4c6a-8435-3f16a42cb8bd" />



<img width="1011" height="446" alt="screenshot 2" src="https://github.com/user-attachments/assets/6aa34d9e-c581-41ca-b30f-6eebd858069c" />



<img width="1354" height="582" alt="latest docker push screenshot 3" src="https://github.com/user-attachments/assets/bcf8144f-5204-4273-a466-da0b8da6760d" />



<img width="1366" height="584" alt="screenshot 5 k8sss" src="https://github.com/user-attachments/assets/2518eb1b-2e62-4c64-8750-64ace338fbe3" />




<img width="1365" height="591" alt="screenshot 6" src="https://github.com/user-attachments/assets/3007e919-06d3-4fc3-b039-dc4ae4cce1e6" />




<img width="1364" height="591" alt="screenshot 7" src="https://github.com/user-attachments/assets/b9e9f1ca-df96-4891-bacf-c8ce3f1b3117" />




<img width="1353" height="592" alt="screenshot 8" src="https://github.com/user-attachments/assets/f046183a-6c4c-4952-a8fe-814e80b8a4d7" />




<img width="1341" height="514" alt="success action" src="https://github.com/user-attachments/assets/a11163f2-19b7-46e9-871a-9b3ffc77d2a3" />




<img width="1352" height="613" alt="problem statement 2 screenshot" src="https://github.com/user-attachments/assets/de68e0cf-457b-4d12-b8f2-ff26a3096d42" />




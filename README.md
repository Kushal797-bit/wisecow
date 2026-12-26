# Cow wisdom web server

## Prerequisites

```
sudo apt install fortune-mod cowsay -y
```

## How to use?

1. Run `./wisecow.sh`
2. Point the browser to server port (default 4499)

## What to expect?
![wisecow](https://github.com/nyrahul/wisecow/assets/9133227/8d6bfde3-4a5a-480e-8d55-3fef60300d98)

# Problem Statement
Deploy the wisecow application as a k8s app

## Requirement
1. Create Dockerfile for the image and corresponding k8s manifest to deploy in k8s env. The wisecow service should be exposed as k8s service.
2. Github action for creating new image when changes are made to this repo
3. [Challenge goal]: Enable secure TLS communication for the wisecow app.

## Expected Artifacts
1. Github repo containing the app with corresponding dockerfile, k8s manifest, any other artifacts needed.
2. Github repo with corresponding github action.
3. Github repo should be kept private and the access should be enabled for following github IDs: nyrahul



## Deployment Notes

### What is included
- **Docker:** `Dockerfile` packages Wisecow on Ubuntu 24.04.
- **Kubernetes:** `k8s/` runs 2 replicas behind a LoadBalancer Service.
- **CI/CD:** `.github/workflows/ci.yaml` builds the image, pushes it to GitHub Container Registry and deploys it through a self-hosted runner.
- **TLS:** an nginx sidecar serves HTTPS with a self-signed certificate.

### Run it locally
Requires Docker Desktop with Kubernetes enabled.

1. Create the TLS certificate and secret (once):

       openssl req -x509 -nodes -newkey rsa:2048 -days 365 -keyout tls.key -out tls.crt -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost"
       kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key

2. Build the image and deploy:

       docker build -t wisecow:v1 .
       kubectl apply -f k8s/

3. Open https://localhost:8443 (HTTP is also available on http://localhost:4499).

The browser shows a warning because the certificate is self-signed.

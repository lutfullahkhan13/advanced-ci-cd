# Advanced CI/CD Pipeline

## Project Overview

An automated CI/CD pipeline for a Python Flask
application using GitHub Actions, Docker, Trivy,
and Docker Hub.

The project demonstrates automated testing,
container security scanning, image publishing,
automated deployment, and automatic rollback.

## Architecture
```text
Developer
    |
GitHub Repository
    |
GitHub Actions
    |
Automated Testing
    |
Docker Build
    |
Trivy Security Scan
    |
Docker Hub
    |
Cron-Based Deployment
    |
Health Check
    |
Success or Automatic Rollback
```

## Features

- Automated testing with Pytest
- CI/CD with GitHub Actions
- Automated Docker image builds
- Security scanning with Trivy
- Automated Docker Hub publishing
- Digest-based deployment
- Automated deployment every 5 minutes
- HTTP health checks
- Automatic rollback on deployment failure
- Deployment locking with flock
- Deployment logging

## Technologies Used

- Linux (Ubuntu)
- Python 3.12
- Flask
- Pytest
- Docker
- Git and GitHub
- GitHub Actions
- Trivy
- Docker Hub
- Bash Scripting
- Cron
- Flock
- Curl

## Installation

### Prerequisites

- Linux
- Docker
- Git
- Curl
- Cron and flock

### Clone the repository

```bash
git clone https://github.com/lutfullahkhan13/advanced-ci-cd.git
cd advanced-ci-cd
```

### Initial Deployment

```bash
docker run -d \
  --name advanced-production \
  -p 127.0.0.1:8092:5000 \
  --restart unless-stopped \
  lutfullahkhan13/advanced-ci-cd:latest
```
### Verify the application
```bash
curl -fsS http://127.0.0.1:8092
```

## Automated Deployment

Make the deployment script executable:

```bash
chmod +x deploy.sh
```
Run the deployment manually:
```bash
./deploy.sh
```
Configure Cron to check for new images
every 5 minutes:
```bash
crontab -e
```
Add the following Cron job:

```text
*/5 * * * * /usr/bin/flock -n /home/USER/.advanced-deploy.lock /home/USER/advanced-ci-cd/deploy.sh >> /home/USER/advanced-deploy.log 2>&1
```
Replace USER and the project path with
your actual username and project location.
Ensure Docker and Cron are running.


## Automatic Rollback

Before deploying a new image, the script
preserves the currently running image.

If the new deployment fails its HTTP
health check, the script restores the
previous image automatically.

### Rollback Test Results

- Unhealthy container deployed
- HTTP health check failed
- Automatic rollback triggered
- Previous application version restored
- HTTP response verified successfully

Result: Rollback successful.

## Security

- Docker images are scanned with Trivy.
- CI fails on HIGH or CRITICAL vulnerabilities.
- Docker Hub credentials use GitHub Secrets.
- Registry publishing is restricted to main
  branch push events.
- Deployment uses image digests.
- Application access is restricted to localhost.
- Sensitive credentials are not stored in code.

## Project Limitations

- This is a learning and portfolio project.
- Deployment requires a running Linux host,
  Docker, and Cron.
- Deployment may cause brief downtime.
- The application uses Flask's development server.
- Rollback depends on the previous local image.
- Security scanning does not guarantee
  complete application security.

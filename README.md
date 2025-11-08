# Codex-Sphere AWS Deployment

**Standalone deployment repository** for deploying Codex-Sphere blockchain node to AWS App Runner.

This repo contains only the deployment configuration - no source code is exposed to AWS.

## Quick Deploy

```bash
# 1. Test with hello world first (recommended)
./test-hello.sh

# 2. Deploy the full node
./deploy-node.sh
```

## What This Deploys

Pre-built Docker image from private registry → AWS App Runner

- HTTP API on port 8080
- HTTPS automatically enabled
- Auto-scaling (1-3 instances)
- Health checks every 30 seconds
- ~$50/month for 24/7 operation

## Files

- `deploy-node.sh` - Deploy production node to App Runner
- `test-hello.sh` - Test deployment with minimal container
- `Dockerfile.hello` - Hello world test image
- `apprunner.yaml` - App Runner configuration
- `README.md` - This file

## Requirements

- Docker installed locally
- AWS CLI configured (`aws configure`)
- AWS account with App Runner permissions

## Architecture

```
You (local)
    ↓
1. Build Docker image locally
    ↓
2. Push to private ECR
    ↓
3. Create App Runner service
    ↓
AWS App Runner pulls from ECR
    ↓
Service running at https://xxxxx.awsapprunner.com
```

**AWS never sees your source code** - only the compiled Docker image.

## Support

See `DEPLOY_GUIDE.md` for detailed instructions.

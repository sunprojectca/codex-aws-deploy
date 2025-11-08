# Deployment Guide

## Prerequisites

1. **AWS CLI** configured:
   ```bash
   aws configure
   ```

2. **Docker** installed and running

3. **Codex binary** built (for node deployment)

## Step 1: Test with Hello World (5 minutes)

```bash
# Test the deployment workflow
./test-hello.sh

# Then create App Runner service in AWS Console:
# - Image URI: (shown after test-hello.sh)
# - Port: 8080
# - Health check: /health
```

Test at: `https://xxxxx.awsapprunner.com/health`

**Delete test service** after confirming it works.

## Step 2: Prepare Node Binary

```bash
# In your main Codex-Sphere-Core repo:
cd /path/to/Codex-Sphere-Core
mkdir -p build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
cmake --build . -j$(nproc)

# Copy to deployment repo:
cd /path/to/codex-aws-deploy
cp ../Codex-Sphere-Core/build/codexd .
cp -r ../Codex-Sphere-Core/build/api .
```

## Step 3: Deploy Production Node

```bash
./deploy-node.sh
```

## Step 4: Create App Runner Service

Go to AWS Console → App Runner → Create service:

1. **Source:**
   - Container registry → Amazon ECR
   - Image URI: (shown after deploy-node.sh)
   - Deployment: Manual

2. **Service:**
   - Name: `codex-sphere-node`
   - Port: `8080`
   - CPU: `1 vCPU`
   - Memory: `2 GB`

3. **Health check:**
   - Path: `/health`

4. **Deploy** (3-5 minutes)

## Step 5: Test Production Node

```bash
curl https://xxxxx.awsapprunner.com/health
curl https://xxxxx.awsapprunner.com/swagger-ui
```

## Updates

To deploy updates:

```bash
# Rebuild in main repo
cd /path/to/Codex-Sphere-Core/build
cmake --build . -j$(nproc)

# Copy to deploy repo
cd /path/to/codex-aws-deploy
cp ../Codex-Sphere-Core/build/codexd .

# Deploy
./deploy-node.sh

# In AWS Console: Service → Deploy → Deploy latest image
```

## Cost

- **Test hello world**: ~$0 (Free Tier)
- **Production node**: ~$50/month (1 vCPU, 2 GB, 24/7)

## Security

✅ AWS never sees your source code  
✅ Only compiled binary pushed to ECR  
✅ Private ECR repository  
✅ No GitHub connection  

## Troubleshooting

**Binary not found:**
```bash
# Make sure you copied both:
ls -lh codexd
ls -lh api/
```

**ECR login fails:**
```bash
aws sts get-caller-identity  # Check credentials
```

**Build fails:**
```bash
# Test locally first:
docker build -f Dockerfile.node -t test .
docker run -p 8080:8080 test
```

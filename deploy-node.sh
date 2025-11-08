#!/bin/bash
# Deploy Codex node to AWS App Runner
set -e

if [ ! -f "codexd" ]; then
    echo "❌ Error: codexd binary not found!"
    echo ""
    echo "Before deploying, you need to:"
    echo "1. Build codexd in your main repo"
    echo "2. Copy the binary here: cp ../Codex-Sphere-Core/build/codexd ."
    echo "3. Copy api folder: cp -r ../Codex-Sphere-Core/build/api ."
    echo ""
    exit 1
fi

IMAGE_NAME="codex-sphere-node"
AWS_REGION=${AWS_REGION:-us-east-1}

echo "🚀 Deploying Codex Node to AWS..."
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_REPO="$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$IMAGE_NAME"

echo "📍 ECR: $ECR_REPO"
echo ""

# Login
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Create repo
aws ecr describe-repositories --repository-names $IMAGE_NAME --region $AWS_REGION 2>/dev/null || \
  aws ecr create-repository --repository-name $IMAGE_NAME --region $AWS_REGION

# Build and push
docker build -f Dockerfile.node -t $IMAGE_NAME:latest .
docker tag $IMAGE_NAME:latest $ECR_REPO:latest
docker push $ECR_REPO:latest

echo ""
echo "✅ Node image pushed: $ECR_REPO:latest"
echo ""
echo "🚀 Create App Runner service:"
echo "   Image URI: $ECR_REPO:latest"
echo "   Port: 8080"
echo "   Health check: /health"
echo "   CPU: 1 vCPU, Memory: 2 GB"

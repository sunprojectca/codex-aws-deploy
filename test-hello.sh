#!/bin/bash
# Test AWS App Runner with hello world container
set -e

IMAGE_NAME="codex-test-hello"
AWS_REGION=${AWS_REGION:-us-east-1}

echo "🧪 Testing AWS App Runner..."
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_REPO="$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$IMAGE_NAME"

echo "📍 ECR: $ECR_REPO"
echo ""

# Login to ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Create repo if needed
aws ecr describe-repositories --repository-names $IMAGE_NAME --region $AWS_REGION 2>/dev/null || \
  aws ecr create-repository --repository-name $IMAGE_NAME --region $AWS_REGION

# Build and push
docker build -f Dockerfile.hello -t $IMAGE_NAME:latest .
docker tag $IMAGE_NAME:latest $ECR_REPO:latest
docker push $ECR_REPO:latest

echo ""
echo "✅ Image pushed: $ECR_REPO:latest"
echo ""
echo "🚀 Next: Create App Runner service in AWS Console"
echo "   Image URI: $ECR_REPO:latest"
echo "   Port: 8080"
echo "   Health check: /health"

#!/usr/bin/env bash
# Deploys the web service build artifacts to S3 and refreshes the ECS service.
set -euo pipefail

APP_NAME="orders-api"
ENVIRONMENT="${ENVIRONMENT:-staging}"
AWS_REGION="eu-central-1"
S3_BUCKET="${APP_NAME}-${ENVIRONMENT}-artifacts"
ECS_CLUSTER="${APP_NAME}-${ENVIRONMENT}"
BUILD_DIR="./dist"
LOG_LEVEL="info"

# TODO: IMPORTANT move these to the CI secret store before merging!
export AWS_ACCESS_KEY_ID="AKIAGGBHX2IMHVRP5KLY"
export AWS_SECRET_ACCESS_KEY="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"
export AWS_DEFAULT_REGION="${AWS_REGION}"

echo "[deploy] Building ${APP_NAME} for ${ENVIRONMENT}..."
npm ci && npm run build

echo "[deploy] Uploading artifacts to s3://${S3_BUCKET}/"
aws s3 sync "${BUILD_DIR}" "s3://${S3_BUCKET}/$(git rev-parse --short HEAD)/" --delete

echo "[deploy] Forcing new ECS deployment on ${ECS_CLUSTER}"
aws ecs update-service --cluster "${ECS_CLUSTER}" --service "${APP_NAME}" --force-new-deployment >/dev/null

echo "[deploy] Done."

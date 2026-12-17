#!/usr/bin/env bash
# End-to-end Week 2 deployment, workspace verification, and cleanup helper.
# Usage:
#   ./scripts/run_week2_demo.sh deploy   # Deploy & verify both dev and prod workspaces
#   ./scripts/run_week2_demo.sh cleanup  # Destroy prod and dev resources after taking screenshots

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOTSTRAP_DIR="$ROOT_DIR/bootstrap"
INFRA_DIR="$ROOT_DIR/infra"
EVIDENCE_DIR="$ROOT_DIR/evidence/week-2"
mkdir -p "$EVIDENCE_DIR"

MODE="${1:-deploy}"

check_aws_session() {
  echo "=== 1. Checking AWS Learner Lab Session & Region ==="
  aws sts get-caller-identity
  echo "Region: $(aws configure get region)"
  date
}

ensure_backend_exists() {
  echo ""
  echo "=== 2. Checking S3 Backend (tf-state-tai) & DynamoDB (tf-locks) ==="
  if ! aws s3api head-bucket --bucket tf-state-tai 2>/dev/null; then
    echo "Bucket tf-state-tai missing — re-running bootstrap..."
    (cd "$BOOTSTRAP_DIR" && ./create_bucket.sh && terraform init && terraform apply -auto-approve)
  fi
  if ! aws dynamodb describe-table --table-name tf-locks >/dev/null 2>&1; then
    echo "DynamoDB table tf-locks missing — re-running bootstrap..."
    (cd "$BOOTSTRAP_DIR" && terraform init && terraform apply -auto-approve)
  fi
  aws s3 ls | grep tf-state-tai
  aws dynamodb describe-table --table-name tf-locks \
    --query "Table.{Name:TableName,Status:TableStatus,Billing:BillingModeSummary.BillingMode}"
}

wait_and_test_alb() {
  local ws="$1"
  local alb_url="$2"
  echo ""
  echo "--- Waiting for [$ws] ALB targets to pass /health check ($alb_url/health) ---"
  for i in $(seq 1 24); do
    code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$alb_url/health" || echo "000")
    if [ "$code" = "200" ]; then
      echo "[$ws] ALB is HEALTHY (HTTP 200) on attempt $i!"
      break
    fi
    echo "  Attempt $i/24: HTTP $code — waiting 10s..."
    sleep 10
  done

  echo ""
  echo "--- Testing Round-Robin Load Balancing across 2 AZs on [$ws] ($alb_url) ---"
  for req in 1 2 3 4; do
    echo "Request #$req:"
    curl -s --max-time 8 "$alb_url" | grep -E "Workspace|Server Name|Instance ID|Instance Type|Availability Zone|Private IPv4" | sed 's/<[^>]*>/ /g; s/^[[:space:]]*//; s/[[:space:]]\+/ /g' || true
  done
}

deploy_all() {
  local log_file="$EVIDENCE_DIR/week2_deploy_verify.log"
  {
    check_aws_session
    ensure_backend_exists

    echo ""
    echo "=== 3. Initializing infra/ with S3 + DynamoDB Remote Backend ==="
    cd "$INFRA_DIR"
    terraform init -reconfigure

    for ws in dev prod; do
      echo ""
      echo "=================================================================="
      echo "=== Deploying Workspace: $ws"
      echo "=================================================================="
      terraform workspace select -or-create=true "$ws"
      terraform workspace list
      terraform plan
      terraform apply -auto-approve
      terraform output

      alb_url="$(terraform output -raw alb_url)"
      wait_and_test_alb "$ws" "$alb_url"
    done

    echo ""
    echo "=== 4. Verifying Separated Workspace State Files on S3 (tf-state-tai) ==="
    aws s3 ls s3://tf-state-tai/ --recursive

    echo ""
    echo "=== 5. Verifying DynamoDB State Lock Digest Entries (tf-locks) ==="
    aws dynamodb scan --table-name tf-locks

    # Switch back to dev workspace for interactive demo / screenshots
    terraform workspace select dev
    echo ""
    echo "=================================================================="
    echo "DONE! Both dev and prod are live. Open URLs in browser for screenshots:"
    echo "  dev  ALB: $(terraform workspace select dev >/dev/null && terraform output -raw alb_url)"
    echo "  prod ALB: $(terraform workspace select prod >/dev/null && terraform output -raw alb_url)"
    terraform workspace select dev >/dev/null
    echo "Remember to run './scripts/run_week2_demo.sh cleanup' when finished!"
    echo "=================================================================="
  } 2>&1 | tee "$log_file"
  sed -i -r 's/\x1B\[[0-9;]*[mK]//g; s/\r//g' "$log_file"
}

cleanup_all() {
  local log_file="$EVIDENCE_DIR/week2_destroy.log"
  {
    check_aws_session
    cd "$INFRA_DIR"
    terraform init

    for ws in prod dev; do
      if terraform workspace list | grep -qE "[[:space:]*]$ws$"; then
        echo ""
        echo "=== Destroying Workspace: $ws ==="
        terraform workspace select "$ws"
        terraform destroy -auto-approve
      fi
    done

    echo ""
    echo "Cleanup complete! S3 bucket (tf-state-tai) and DynamoDB table (tf-locks) remain intact."
    date
  } 2>&1 | tee "$log_file"
  sed -i -r 's/\x1B\[[0-9;]*[mK]//g; s/\r//g' "$log_file"
}

case "$MODE" in
  deploy)
    deploy_all
    ;;
  cleanup|destroy)
    cleanup_all
    ;;
  *)
    echo "Usage: $0 {deploy|cleanup}"
    exit 1
    ;;
esac

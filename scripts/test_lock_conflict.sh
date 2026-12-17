#!/usr/bin/env bash
# Simulates Developer 2 attempting a concurrent Terraform operation from a separate
# working directory while Developer 1 holds the DynamoDB state lock in infra/.
#
# Steps:
#   1. In Terminal 1:
#        cd infra
#        terraform workspace select dev
#        terraform apply -var="project_name=terraform-state-locking-test"
#      (STOP at "Enter a value:" prompt — do NOT type yes/no yet! Lock is now held in DynamoDB.)
#
#   2. In Terminal 2:
#        ./scripts/test_lock_conflict.sh
#      (Captures active LockID in DynamoDB + "Error acquiring the state lock" into evidence/week-2/)
#
#   3. Back in Terminal 1: type "no" to release the lock cleanly.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EVIDENCE_DIR="$ROOT_DIR/evidence/week-2"
PEER_DIR="/tmp/tf-peer-dev2"
mkdir -p "$EVIDENCE_DIR"

rm -rf "$PEER_DIR"
mkdir -p "$PEER_DIR"
cp -r "$ROOT_DIR/modules" "$ROOT_DIR/infra" "$PEER_DIR/"
rm -rf "$PEER_DIR/infra/.terraform"

TARGET_WS="${1:-dev}"
LOG_FILE="$EVIDENCE_DIR/dynamodb_lock_test.log"

{
  echo "=== Developer 2 Concurrent State Lock Test (Workspace: $TARGET_WS) ==="
  aws sts get-caller-identity
  date

  echo ""
  echo "=== 1. Active Lock Item in DynamoDB Table (tf-locks) ==="
  aws dynamodb scan --table-name tf-locks

  echo ""
  echo "=== 2. Initializing Second Working Copy ($PEER_DIR/infra) ==="
  cd "$PEER_DIR/infra"
  terraform init -no-color
  terraform workspace select "$TARGET_WS" -no-color

  echo ""
  echo "=== 3. Running Concurrent 'terraform plan' (Expected: Error acquiring the state lock) ==="
  set +e
  terraform plan -lock-timeout=2s -no-color
  rc=$?
  set -e
  echo ""
  echo "Terraform exited with code: $rc (non-zero confirms DynamoDB lock blocked concurrent run)"
} 2>&1 | tee "$LOG_FILE"

rm -rf "$PEER_DIR"
echo ""
echo "Saved lock conflict log to: $LOG_FILE"

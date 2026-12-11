#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_PAGER=""

s3local() {
  aws --endpoint-url http://localhost:4566 --region us-east-1 s3api "$@"
}

bucket=$(tofu output -raw dr_bucket_name)
key="recovery-test/$(cat /proc/sys/kernel/random/uuid).txt"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

status=$(s3local get-bucket-versioning --bucket "$bucket" --query Status --output text)
echo "Bucket: $bucket | Versioning: $status | Key: $key"
[[ "$status" == Enabled ]] || { echo "FAIL: versioning is not enabled" >&2; exit 1; }

printf 'original content\n' > "$work/v1"
printf 'updated content\n' > "$work/v2"

put_version() {
  s3local put-object --bucket "$bucket" --key "$key" --body "$1" \
    --query VersionId --output text
}

v1=$(put_version "$work/v1")
v2=$(put_version "$work/v2")
echo "Version 1: $v1"
echo "Version 2: $v2"
for version in "$v1" "$v2"; do
  case "$version" in
    ''|None|null) echo "FAIL: S3 returned no version ID" >&2; exit 1 ;;
  esac
done
[[ "$v1" != "$v2" ]] || { echo "FAIL: identical version IDs" >&2; exit 1; }

s3local get-object --bucket "$bucket" --key "$key" "$work/current" >/dev/null
cmp "$work/v2" "$work/current"

s3local get-object --bucket "$bucket" --key "$key" --version-id "$v1" \
  "$work/recovered" >/dev/null
cmp "$work/v1" "$work/recovered"
echo "PASS: current content is v2; recovered v1 matches the original."

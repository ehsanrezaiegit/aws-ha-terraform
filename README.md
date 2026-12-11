# Multi-AZ infrastructure lab with OpenTofu and LocalStack

This lab provisions a VPC across two Availability Zones, one private EC2 instance per zone, and a versioned S3 bucket. The recovery exercise uses the AWS CLI on the host to retrieve an earlier object version after an overwrite.

## Architecture

| Zone | Public subnet | Private subnet | Compute |
| --- | --- | --- | --- |
| us-east-1a | 10.0.1.0/24 | 10.0.11.0/24 | One private t3.micro |
| us-east-1b | 10.0.2.0/24 | 10.0.12.0/24 | One private t3.micro |

Both public subnets share a default route through the VPC internet gateway. The private subnets use local VPC routing. The application security group permits inbound TCP port 80 from 10.0.0.0/16. The EC2 definitions illustrate placement across zones. Application failover, instance replacement, and cross-region data recovery are outside the demonstrated scope.

## Run locally

The recorded run used Ubuntu on WSL2, OpenTofu 1.13.11, AWS provider 5.100.0, LocalStack Community 4.4.0, and AWS CLI 2.31.35. Run the commands from the repository root in Bash. The provider uses local test credentials and connects to LocalStack on port 4566.

If LocalStack is already running on that port, reuse it. For a fresh, disposable emulator with Docker, start a separate lab on a host with port 4566 free:

```bash
docker run -d --name aws-ha-lab -p 127.0.0.1:4566:4566 \
  -e SERVICES=ec2,s3,iam localstack/localstack:4.4.0
```

Once LocalStack is ready, check its health and review the plan:

```bash
curl -fsS http://localhost:4566/_localstack/health
tofu fmt -check -diff -recursive
tofu init -lockfile=readonly
tofu validate
tofu plan
```

On an empty lab, run `tofu apply` and review the proposed resources before confirming. For an existing lab with a matching state, proceed directly to the recovery test when the plan reports no changes. Keep each lab's OpenTofu state paired with its emulator.

## Verify S3 recovery

```bash
bash scripts/test-s3-recovery.sh
```

The test reads the bucket name from the OpenTofu output, checks versioning, and uploads two different files under one unique key. It downloads the current object and the first version by ID, then compares each download with its original bytes. The two versions remain under the printed key for inspection.

## Recorded checks

| Check | Observed result |
| --- | --- |
| OpenTofu configuration | Formatting check produced no diff. Initialization and validation succeeded. |
| Existing LocalStack environment | The plan refreshed 14 resources and reported no changes. |
| S3 versioning | Enabled on ha-dr-backup-bucket-localstack. |
| Overwrite and recovery | The two writes returned distinct version IDs. The default read matched v2, and the version-specific read matched v1 byte for byte. |

The recorded plan used an existing environment. Provisioning from empty state is a separate acceptance check.

## Cleanup

In a disposable lab, remove test object versions and any delete markers before destroying the versioned bucket. Review `tofu plan -destroy` before using `tofu destroy`. If you started the disposable container above, you can then remove it with `docker rm -f aws-ha-lab`.

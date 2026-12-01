- [![Terraform CI](https://github.com/arpita595/secure-landing-zone/actions/workflows/terraform.yml/badge.svg)](https://github.com/arpita595/secure-landing-zone/actions/workflows/terraform.yml)

# secure-landing-zone

A Terraform module that describes an AWS VPC, public/private subnets, internet gateway, NAT gateway, and a bastion security group that only allows SSH from one specific IP, plus a GitHub Actions pipeline that checks the code on every PR.

The CI is 100% free: no AWS account, no LocalStack, no secrets. It runs format checks, `terraform validate`, `terraform test` with a mocked AWS provider, TFLint, Checkov, and Trivy. It does **not** create anything in AWS — it just proves the code is valid and doesn't contain obvious security mistakes.

## What's in here
```
secure-landing-zone/
├── .github/workflows/terraform.yml # CI pipeline
├── envs/dev/ # dev environment that calls the module
│ ├── main.tf / variables.tf / outputs.tf
│ ├── backend.tf # S3 backend definition , skipped in CI with -backend=false so no bucket needed
│ ├── oidc.tf # GitHub→AWS keyless auth template
│ └── network.tftest.hcl # mocked test, no cloud needed
├── modules/network/ # the reusable VPC module
├── .checkov.yaml / .trivyignore / .tflint.hcl
└── README.md
```
## The network it describes

Internet
   |
[Internet Gateway]
   |
Public Subnet A / Public Subnet B (NAT Gateway lives here)
   |
Private Subnet A / Private Subnet B (for apps later) 

The bastion SG allows SSH only from a single admin `/32` IP. `0.0.0.0/0` is never allowed and the variable has a `validation` block plus a Checkov gate so it can't sneak back in.

## What CI runs on every push/PR to main

1. `terraform fmt -check` — formatting must be clean
2. `terraform init -backend=false` + `terraform validate` - code must parse
3. `terraform test` — uses `mock_provider "aws"`, asserts the VPC gets 2 public + 2 private subnets with the expected CIDRs
4. TFLint with the AWS ruleset
5. Checkov — fails the build on violations, summary in the run's **Summary** tab + uploaded as an artifact
6. Trivy `config` scan — HIGH/CRITICAL findings fail the build

## Run it locally (Windows)

```cmd
cd envs\dev
terraform init -backend=false
terraform validate
terraform test
```

Limits
This proves the Terraform is valid and passes policy scans. It has not been applied to a real AWS account. backend.tf (S3 remote state with DynamoDB locking) and oidc.tf (OIDC federation, so GitHub Actions assumes an IAM role instead of using access keys) are kept as ready-to-use templates. If I ever deploy for real, I'd uncomment the backend, bootstrap the OIDC role manually once, and always terraform destroy afterwards, because the NAT gateway costs $0.045/hr ($32/month) even if everything else is free.

Side note: the first version of this used LocalStack in CI and failed 9 times because the newer image demands an auth token. Dropping it for static checks + mock tests was the right call.

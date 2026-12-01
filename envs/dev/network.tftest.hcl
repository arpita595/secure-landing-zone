mock_provider "aws" {
  override_data {
    target = data.aws_iam_policy_document.github_trust
    values = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"sts:AssumeRoleWithWebIdentity\",\"Principal\":{\"Federated\":\"arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com\"}}]}"
    }
  }
}

variables {
  admin_ip_cidr = "203.0.113.10/32"
}

run "verify_network_topology" {
  command = apply

  assert {
    condition     = module.network.vpc_cidr_block == "10.0.0.0/16"
    error_message = "VPC CIDR block must be 10.0.0.0/16"
  }

  assert {
    condition     = length(module.network.public_subnet_ids) == 2
    error_message = "Expected exactly 2 public subnets"
  }

  assert {
    condition     = length(module.network.private_subnet_ids) == 2
    error_message = "Expected exactly 2 private subnets"
  }
}
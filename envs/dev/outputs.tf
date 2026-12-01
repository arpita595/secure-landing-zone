output "vpc_id" {
  description = "VPC ID for the dev environment"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs for the dev environment"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs for the dev environment"
  value       = module.network.private_subnet_ids
}

output "github_actions_role_arn" {
  description = "IAM Role ARN for GitHub Actions OIDC federation"
  value       = aws_iam_role.github_actions.arn
}
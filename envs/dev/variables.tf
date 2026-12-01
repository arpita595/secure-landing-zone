variable "aws_region" {
  description = "AWS region for the dev landing zone"
  type        = string
  default     = "us-east-1"
}

variable "admin_ip_cidr" {
  description = "Trusted admin IPv4 CIDR (/32) allowed for SSH ingress"
  type        = string
  default     = "203.0.113.10/32"

  validation {
    condition     = can(cidrhost(var.admin_ip_cidr, 0)) && var.admin_ip_cidr != "0.0.0.0/0"
    error_message = "admin_ip_cidr must be a valid CIDR block and must never be 0.0.0.0/0."
  }
}
terraform {
  backend "s3" {
    bucket       = "arpita595-tfstate-landingzone"
    key          = "dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
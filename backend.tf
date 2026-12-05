terraform {
  backend "s3" {
    bucket       = "eric-taylor-terraform-bucket"
    key          = "huma/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
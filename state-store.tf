terraform {
  backend "s3" {
    bucket       = "balvinder-terraform-bucket"
    key          = "terraform"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
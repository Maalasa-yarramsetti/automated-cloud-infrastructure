resource "aws_instance" "my_server" {
  ami           = "ami-0f58b397bc5c1f2e8" # Example Amazon Linux 2023 AMI (verify for your region)
  instance_type = "t2.micro"

  tags = {
    Name = "Terraform-Server"
  }
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "dushyant-terraform-nomad-2026"

  tags = {
    Name        = "Terraform Demo Bucket"
    Environment = "Dev"
    Owner       = "Dushyant"
  }
}
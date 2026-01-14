terraform {
	required_providers {
		aws = {
			source  = "hashicorp/aws"
			version = "~> 5.0"
		}
		random = {
			source  = "hashicorp/random"
			version = "~> 3.0"
		}
	}
}

provider "aws" {
	region = var.region
}

data "aws_availability_zones" "available" {}

variable "region" {
	type    = string
	default = "us-east-1"
}

variable "vpc_cidr" {
	type    = string
	default = "10.0.0.0/16"
}

variable "public_subnets" {
	type = list(string)
	default = ["10.0.1.0/24", "10.0.2.0/24"]
}

resource "aws_vpc" "main" {
	cidr_block           = var.vpc_cidr
	enable_dns_support   = true
	enable_dns_hostnames = true

	tags = {
		Name = "crs-vpc"
	}
}

resource "aws_internet_gateway" "igw" {
	vpc_id = aws_vpc.main.id

	tags = {
		Name = "crs-igw"
	}
}

resource "aws_subnet" "public" {
	count                   = length(var.public_subnets)
	vpc_id                  = aws_vpc.main.id
	cidr_block              = var.public_subnets[count.index]
	map_public_ip_on_launch = true
	availability_zone       = data.aws_availability_zones.available.names[count.index]

	tags = {
		Name = "crs-public-${count.index + 1}"
	}
}

resource "aws_route_table" "public" {
	vpc_id = aws_vpc.main.id

	route {
		cidr_block = "0.0.0.0/0"
		gateway_id = aws_internet_gateway.igw.id
	}

	tags = {
		Name = "crs-public-rt"
	}
}

resource "aws_route_table_association" "public_assoc" {
	count          = length(aws_subnet.public)
	subnet_id      = aws_subnet.public[count.index].id
	route_table_id = aws_route_table.public.id
}

resource "random_id" "bucket_suffix" {
	byte_length = 4
}

resource "aws_s3_bucket" "bucket" {
  bucket = "crs-bucket-${random_id.bucket_suffix.hex}"
  tags   = { Name = "crs-bucket", Environment = "dev" }
}
resource "aws_s3_bucket_ownership_controls" "bucket_oc" {
  bucket = aws_s3_bucket.bucket.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}
resource "aws_s3_bucket_acl" "bucket_acl" {
  depends_on = [aws_s3_bucket_ownership_controls.bucket_oc]
  bucket     = aws_s3_bucket.bucket.id
  acl        = "private"
}
resource "aws_s3_bucket_public_access_block" "bucket_pab" {
  bucket                  = aws_s3_bucket.bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}  
output "vpc_id" {
	value = aws_vpc.main.id
}

output "public_subnet_ids" {
	value = aws_subnet.public[*].id
}

output "s3_bucket" {
	value = aws_s3_bucket.bucket.bucket
}


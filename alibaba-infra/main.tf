terraform {
  required_providers {
    alicloud = {
      source  = "aliyun/alicloud"
      version = "~> 1.220" 
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "alicloud" {
  region = var.region
}


data "alicloud_zones" "available" {
  available_resource_creation = "VSwitch"
}


variable "region" {
  type    = string
  default = "cn-hangzhou"
}

variable "vpc_cidr" {
  type    = string
  default = "172.16.0.0/12"
}

variable "vswitch_cidrs" {
  type    = list(string)
  default = ["172.16.1.0/24", "172.16.2.0/24"]
}


resource "alicloud_vpc" "main" {
  vpc_name   = "crs-vpc"
  cidr_block = var.vpc_cidr
}

resource "alicloud_vswitch" "public" {
  count        = length(var.vswitch_cidrs)
  vpc_id       = alicloud_vpc.main.id
  cidr_block   = var.vswitch_cidrs[count.index]
  zone_id      = data.alicloud_zones.available.zones[count.index].id
  vswitch_name = "crs-vswitch-${count.index + 1}"
}


resource "random_id" "bucket_suffix" {
  byte_length = 4
}


resource "alicloud_oss_bucket" "bucket" {
  bucket = "crs-oss-bucket-${random_id.bucket_suffix.hex}"
  
  tags = {
    Name        = "crs-oss"
    Environment = "dev"
  }
}

resource "alicloud_oss_bucket_acl" "bucket_acl" {
  bucket = alicloud_oss_bucket.bucket.bucket
  acl    = "private"
}

resource "alicloud_oss_bucket_public_access_block" "bucket_pab" {
  bucket              = alicloud_oss_bucket.bucket.bucket
  block_public_access = true
}


output "vpc_id" {
  value = alicloud_vpc.main.id
}

output "vswitch_ids" {
  value = alicloud_vswitch.public[*].id
}

output "oss_bucket_name" {
  value = alicloud_oss_bucket.bucket.bucket
}
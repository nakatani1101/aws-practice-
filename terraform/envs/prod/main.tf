
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project = var.project
      Env     = var.env
    }
  }
}

module "network" {
  source   = "../../modules/network"
  vpc_cidr = var.vpc_cidr
  subnets  = var.subnets
  region   = var.region
}

module "security" {
  source = "../../modules/security"

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids

  vpc_cidr = var.vpc_cidr
  app_port = var.app_port
  db_port  = var.db_port
}

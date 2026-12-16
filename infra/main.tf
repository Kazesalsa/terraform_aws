# ------------------------------------------------------------------------------
# Per-Workspace Configuration (dev vs. prod)
# ------------------------------------------------------------------------------
locals {
  workspace_configs = {
    dev = {
      vpc_cidr            = "10.0.0.0/16"
      public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
      instance_type       = "t3.micro"
      instance_count      = 2
      root_volume_size    = 10
    }
    prod = {
      vpc_cidr            = "10.1.0.0/16"
      public_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]
      instance_type       = "t3.small"
      instance_count      = 2
      root_volume_size    = 16
    }
  }

  environment = contains(keys(local.workspace_configs), terraform.workspace) ? terraform.workspace : "dev"
  cfg         = local.workspace_configs[local.environment]
  name_prefix = "tf-lab-${local.environment}"
}

# ------------------------------------------------------------------------------
# 1. Networking Module (VPC + 2 Public Subnets + IGW + Security Groups)
# ------------------------------------------------------------------------------
module "vpc" {
  source = "../modules/vpc"

  name_prefix         = local.name_prefix
  vpc_cidr            = local.cfg.vpc_cidr
  azs                 = var.azs
  public_subnet_cidrs = local.cfg.public_subnet_cidrs
}

# ------------------------------------------------------------------------------
# 2. Compute Module (EC2 Web Servers across 2 AZs)
# ------------------------------------------------------------------------------
module "ec2" {
  source = "../modules/ec2"

  name_prefix           = local.name_prefix
  environment           = local.environment
  instance_count        = local.cfg.instance_count
  instance_type         = local.cfg.instance_type
  subnet_ids            = module.vpc.public_subnet_ids
  ec2_security_group_id = module.vpc.ec2_security_group_id
  iam_instance_profile  = var.iam_instance_profile
  root_volume_size      = local.cfg.root_volume_size
}

# ------------------------------------------------------------------------------
# 3. Load Balancing Module (Internet-facing ALB -> EC2 Target Group)
# ------------------------------------------------------------------------------
module "alb" {
  source = "../modules/alb"

  name_prefix           = local.name_prefix
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  alb_security_group_id = module.vpc.alb_security_group_id
  target_instance_ids   = module.ec2.instance_ids
}

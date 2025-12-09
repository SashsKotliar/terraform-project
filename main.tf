module "vpc" {
  source = "./modules/vpc"

  vpc_cidr = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones = var.availability_zones
}

#ssm connection
resource "aws_iam_instance_profile" "ssm_instance_profile" {
  name = "instance-profile-ssm"
  role = "EC2-SSM"
}

module "ec2" {
  source = "./modules/ec2"

  name = var.ec2_name
  ami = var.ami
  instance_type = var.instance_type
  subnet_id = module.vpc.private_subnet_ids[0]
  key_name = var.key_name
  security_group_ids = [aws_security_group.ec2_sg.id]
  root_volume_size = var.root_volume_size
  root_volume_type = var.root_volume_type
  root_volume_delete_on_termination = var.root_volume_delete_on_termination
  iam_instance_profile = aws_iam_instance_profile.ssm_instance_profile.name
  user_data = file("./user_data/gitlab.sh")
}

resource "aws_volume_attachment" "attached" {
  device_name = var.device_name
  volume_id = var.gitlab_ebs_id
  instance_id = module.ec2.instance_id
}

###########################################3
resource "aws_security_group" "alb_sg" {
  #remake as dynamic block
  name        = "alb-sg"
  description = "ALB security group"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
#############################################

resource "aws_security_group" "ec2_sg" {
  name        = "ec2-sg"
  description = "Allow http from alb"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port = 80
    to_port   = 80
    protocol  = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }
  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

module "eks" {
  source = "./modules/eks"
  vpc_id = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids
  cluster_name = var.cluster_name
  k8s_version = var.k8s_version
  cluster_role = var.cluster_role
  node_group_name = var.node_group_name
  node_group_role = var.node_group_role
  node_ami_id = var.node_ami_id
  node_instance_type = var.node_instance_type
  node_desired_count = var.node_desired_count
  node_min_count = var.node_min_count
  node_max_count = var.node_max_count
  app_port = var.app_port
  alb_sg_id = aws_security_group.alb_sg.id   # pass SG
}

#vpn peering for ebs access
resource "aws_vpc_peering_connection" "eks_to_efs" {
  vpc_id      = module.vpc.vpc_id
  peer_vpc_id = var.efs_vpc_id
  auto_accept = true
}

# EKS → EFS route
resource "aws_route" "eks_to_efs" {
  route_table_id             = module.vpc.private_route_table_id
  destination_cidr_block     = var.efs_vpc_cidr
  vpc_peering_connection_id  = aws_vpc_peering_connection.eks_to_efs.id
}

# EFS → EKS route
resource "aws_route" "efs_to_eks" {
  route_table_id             = var.efs_route_table
  destination_cidr_block     = var.vpc_cidr
  vpc_peering_connection_id  = aws_vpc_peering_connection.eks_to_efs.id
}

#EFS security groups
resource "aws_security_group_rule" "efs_allow_eks" {
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  security_group_id        = "sg-006093490794a8447"  #sg attached to ebs
  cidr_blocks = [var.vpc_cidr]  #This is not secure - all instances from vpc can reach ebs
}

module "alb" {
  source = "terraform-aws-modules/alb/aws"
  name = "gitlab-alb"
  load_balancer_type = "application"
  vpc_id = module.vpc.vpc_id
  subnets = module.vpc.public_subnet_ids
  security_groups = [aws_security_group.alb_sg.id]
  enable_deletion_protection = false

  listeners = {

    https = {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = var.acm_certificate_arn

      forward = {
        target_group_key = "gitlab" #change
      }
    }

    http_redirect = {
      port     = 80
      protocol = "HTTP"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }
  target_groups = {
    gitlab = {
      name_prefix = "git"
      protocol    = "HTTP"
      port        = 80
      target_type = "instance"
      target_id = module.ec2.instance_id

      health_check = {
        path                = "/users/sign_in"
        protocol            = "HTTP"
        matcher             = "200-399"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 5
        unhealthy_threshold = 2
      }
    }
  }
}

resource "cloudflare_dns_record" "gitlab" {
  zone_id = var.zone_id
  name    = "terra-gitlab"          # Creates terra-gitlab.skyb.boo
  content   = module.alb.dns_name
  type    = "CNAME"
  ttl     = 1
  proxied = false                   # false to use ALB ACM certificate safely
}

resource "aws_route53_zone" "private" {
  name = var.private_domain
  vpc {
    vpc_id = module.vpc.vpc_id
  }
  comment = "Terraform private hosted zone"
}

#records
resource "aws_route53_record" "gitlab_private" {
  name    = "gitlab"
  type    = "A"
  zone_id = aws_route53_zone.private.zone_id
  ttl = 3600
  records = [module.ec2.instance_private_ip]
}


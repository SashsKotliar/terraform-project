variable "region" {
    description = "AWS region"
    type = string
    default = "eu-north-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default = "10.2.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "List of public subnet CIDRs"
  type        = list(string)
  default = [
    "10.2.1.0/24",
    "10.2.2.0/24"
  ]
}

variable "private_subnet_cidrs" {
  description = "List of private subnet CIDRs"
  type        = list(string)
  default = [
    "10.2.101.0/24",
    "10.2.102.0/24"
  ]
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default = [
    "eu-north-1a",
    "eu-north-1b"
  ]
}

variable "ami" {
  description = "AMI ID for EC2"
  type        = string
  default = "ami-03b2f85e07babe84b"

}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default = "m7i-flex.large"
}

variable "key_name" {
  description = "SSH key name"
  type        = string
  default = "ec2-key"

}

variable "root_volume_size" {
  description = "EC2 root volume size in GB"
  type        = number
  default = 20
}

variable "root_volume_type" {
  description = "Type of the root EBS volume"
  type = string
  default = "gp3"
}

variable "root_volume_delete_on_termination" {
  description = "Whether to delete root volume on instance termination"
  type = bool
  default = true
}

variable "ec2_name" {
  description = "Name tag for EC2"
  type        = string
  default = "gitlab"
}
####################################
variable "cluster_name" {
  description = "Name of EKS cluster"
  type = string
  default = "eks-project-cluster"
}

variable "k8s_version" {
  description = "Kubernetes version"
  type = string
  default = "1.34"
}

variable "cluster_role" {
  description = "IAM role for EKS cluster"
  type = string #?
  default = "arn:aws:iam::495930421236:role/ClusterRole"
}

variable "node_group_name" {
  description = "Name for the self-managed node group"
  type = string
  default = "eks-project-node-group"
}

variable "node_group_role" {
  description = "IAM role for workers in node group"
  type = string
  default = "arn:aws:iam::495930421236:role/MyNodeGroupEC2"
}

variable "node_ami_id" {
  description = "AMI id for worked nodes"
  type = string
  default = "ami-05c4946c5bc4e7251"
}

variable "node_instance_type" {
  description = "EC2 instance type for nodes"
  type = string
  default = "t3.small"
}

variable "node_desired_count" {
  description = "Desired number of EC2 worker nodes"
  type = number
  default = 2
}

variable "node_min_count" {
  description = "Min number of EC2 worker nodes"
  type = number
  default = 2
}

variable "node_max_count" {
  description = "Max number of EC2 worker nodes"
  type = number
  default = 3
}

variable "app_port" {
  description = "Port that application on worker nodes listens to"
  type = number
  default = 5000
}

variable "gitlab_ebs_id" {
  description = "ID of the pre-existing EBS volume to attach to EC2"
  type = string
  default = "vol-061d4c987c4f8c104"
}

variable "device_name" {
  description = "ID of the pre-existing EBS volume to attach to EC2"
  type = string
  default = "/dev/sdf"
}

variable "efs_vpc_id" {
  description = "VPC in which efs is located"
  type = string
  default = "vpc-0df3d18605a4fb525"
}

variable "efs_vpc_cidr" {
  description = "VPC cidr where is efs"
  type = string
  default = "10.1.0.0/16"
}

variable "efs_route_table" {
  description = "Route table associated to efs subnets"
  type = string
  default = "rtb-022fbbe06f00aa7b1"
}

variable "acm_certificate_arn" {
  description = "Certificate for *.skyb.boo domain"
  type = string
  default = "arn:aws:acm:eu-north-1:495930421236:certificate/39744268-da5e-4507-8bb5-d698c9e856c5"
}

variable "cloudflare_api_token" {
  description = "Cloudflare API token"
  type        = string
  sensitive   = true
}

variable "zone_id" {
  description = "My domain zone id"
  type = string
  default = "574fda82e300d12af86912397a25ef8b"
}

variable "private_domain" {
  description = "Private DNS name for internal records in route53 private zone"
  type = string
  default = "tf.internal"
}



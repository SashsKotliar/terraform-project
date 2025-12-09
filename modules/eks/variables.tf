variable "cluster_name" {
  description = "Name of EKS cluster"
  type = string
}

variable "k8s_version" {
  description = "Kubernetes version"
  type = string
}

variable "vpc_id" {
  description = "VPC ID for the cluster"
  type = string
}

variable "subnet_ids" {
  description = "List of subnets where control plane will be reachable"
  type = list(string)
}

variable "cluster_role" {
  description = "IAM role for EKS cluster"
  type = string #?
}

variable "node_group_name" {
  description = "Name for the self-managed node group"
}

variable "node_group_role" {
  description = "IAM role for workers in node group"
  type = string #?
}

variable "node_ami_id" {
  description = "AMI id for worked nodes"
  type = string
}

variable "node_instance_type" {
  description = "EC2 instance type for nodes"
  type = string
}

variable "node_desired_count" {
  description = "Desired number of EC2 worker nodes"
  type = number
}

variable "node_min_count" {
  description = "Min number of EC2 worker nodes"
  type = number
}

variable "node_max_count" {
  description = "Max number of EC2 worker nodes"
  type = number
}

variable "app_port" {
  description = "Port that application on worker nodes listens to"
  type = number
}

variable "alb_sg_id" { #get from root module
  type        = string
  description = "Security group ID of the ALB to allow traffic from"
}


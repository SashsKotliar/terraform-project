variable "name" {
  description = "Name of ec2 instance"
  type = string
}

variable "ami" {
  description = "AMI id to use for instance"
  type = string
}

variable "instance_type" {
  type = string
}

variable "subnet_id" {
  description = "Subnet ID to launch instance in"
  type = string
}

variable "key_name" {
  description = "Name of SSH key to connect the instance"
  type = string
}

variable "root_volume_size" {
  description = "Size of the root volume in GB"
  type = number
}

variable "root_volume_type" {
  description = "Type of the root EBS volume"
  type = string
}

variable "root_volume_delete_on_termination" {
  description = "Whether to delete root volume on instance termination"
  type = bool
}

variable "security_group_ids" {
  description = "List of security groups IDs"
  type = list(string)
}

variable "user_data" {
  type = string
  default = null
}

variable "iam_instance_profile" {
  description = "IAM instance profile name for ssm"
  type = string
}





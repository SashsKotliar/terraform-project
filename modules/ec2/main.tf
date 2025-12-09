resource "aws_instance" "ec2" {
  ami = var.ami
  instance_type = var.instance_type
  subnet_id = var.subnet_id
  key_name = var.key_name
  vpc_security_group_ids = var.security_group_ids
  user_data = var.user_data
  iam_instance_profile = var.iam_instance_profile
  
  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
    delete_on_termination = var.root_volume_delete_on_termination
  }

  tags = {
    Name = var.name
  }
}


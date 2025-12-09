output "vpc_id" {
  value = module.vpc.vpc_id
}

output "gitlab_server_id" {
  value = module.ec2.instance_id
}

output "cluster_id" {
  value = module.eks.eks_id
}

output "node_group_id" {
  value = module.eks.node_group_id
}

output "efs_peer_connection" {
  value = aws_vpc_peering_connection.eks_to_efs.id
}



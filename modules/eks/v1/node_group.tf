resource "aws_eks_node_group" "managed" {
  cluster_name    = aws_eks_cluster.cluster.name
  node_group_name = "${var.cluster_name}-nodegroup"
  node_role_arn   = aws_iam_role.node_group.arn
  subnet_ids      = var.subnet_ids

  capacity_type  = var.node_capacity_type
  instance_types = var.node_instance_types
  ami_type       = var.node_ami_type
  version        = var.kubernetes_version

  scaling_config {
    desired_size = 2
    min_size     = 2
    max_size     = var.node_max_size
  }
}

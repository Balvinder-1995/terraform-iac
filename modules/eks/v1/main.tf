# cluster additional security group
resource "aws_security_group" "cluster_additional_sg" {
  name   = "${var.cluster_name}-cluster-additional-sg"
  vpc_id = var.vpc_id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_vpc_security_group_ingress_rule" "additional_sg_bastion" {
  security_group_id            = aws_security_group.cluster_additional_sg.id
  from_port                    = 443
  ip_protocol                  = "tcp"
  to_port                      = 443
  referenced_security_group_id = var.bastion_sg_id
}

resource "aws_eks_cluster" "cluster" {
  name     = var.cluster_name
  role_arn = aws_iam_role.cluster.arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids              = var.subnet_ids
    endpoint_private_access = true
    endpoint_public_access  = false
    security_group_ids      = [aws_security_group.cluster_additional_sg.id]
  }
  enabled_cluster_log_types = var.enabled_cluster_log_types
  access_config {
    authentication_mode                         = var.cluster_authentication_mode
    bootstrap_cluster_creator_admin_permissions = true
  }
}

resource "aws_eks_addon" "this" {
  for_each = var.addons
  cluster_name = aws_eks_cluster.cluster.name
  addon_name   = each.key

  addon_version               = each.value.addon_version
  configuration_values        = each.value.configuration_values
  resolve_conflicts_on_create = each.value.resolve_conflicts_on_create
  resolve_conflicts_on_update = each.value.resolve_conflicts_on_update
  service_account_role_arn    = each.value.service_account_role_arn

  tags = var.tags
}

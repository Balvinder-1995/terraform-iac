resource "aws_eks_addon" "cloudwatch" {
  count = var.enable_container_insights ? 1 : 0
  cluster_name = aws_eks_cluster.cluster.name
  addon_name = "amazon-cloudwatch-observability"
}

resource "aws_iam_role_policy_attachment" "node_group_cloudwatch_agent_server" {
  count = var.enable_container_insights ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  role       = aws_iam_role.node_group.name
}
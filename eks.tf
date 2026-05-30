module "eks" {
  source = "./modules/eks/v1"

  kubernetes_version          = var.kubernetes_version
  cluster_name                = var.cluster_name
  subnet_ids                  = module.vpc.private_subnets
  cluster_authentication_mode = var.cluster_authentication_mode
  enabled_cluster_log_types   = var.enabled_cluster_log_types
  bastion_sg_id               = var.bastion_sg_id
  vpc_id                      = module.vpc.vpc_id
  addons                      = var.eks_addons
  node_capacity_type          = var.node_capacity_type
  node_instance_types         = var.node_instance_types
  node_ami_type               = var.node_ami_type
  node_max_size               = var.node_max_size
  enable_container_insights   = var.enable_container_insights
  enable_karpenter            = var.enable_karpenter
}

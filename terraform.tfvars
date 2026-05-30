region = "ap-south-1"

# vpc related variables
vpc_name                    = "balvinder-vpc"
vpc_cidr                    = "10.0.0.0/16"
vpc_azs                     = ["ap-south-1a", "ap-south-1b"]
vpc_private_subnets         = ["10.0.1.0/24", "10.0.2.0/24"]
vpc_public_subnets          = ["10.0.11.0/24", "10.0.12.0/24"]
vpc_enable_nat_gateway      = true
vpc_single_nat_gateway      = true
vpc_enable_dns_hostnames    = true
vpc_enable_dns_support      = true
vpc_map_public_ip_on_launch = true



# eks related variables
cluster_name                = "balvinder"
kubernetes_version          = "1.35"
cluster_authentication_mode = "API"
enabled_cluster_log_types   = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
bastion_sg_id               = "sg-0f79ff1cf1b2564bd"
eks_addons = {
  vpc-cni                = {}
  kube-proxy             = {}
  eks-pod-identity-agent = {}
}
node_capacity_type        = "ON_DEMAND"
node_instance_types       = ["t3a.medium"]
node_ami_type             = "BOTTLEROCKET_x86_64"
node_max_size             = 2
enable_container_insights = true
enable_karpenter          = false # enable this when you want to have karpenter deployed in eks cluster. Make sure you run terraform apply from bastion which is authenticated to EKS cluster.

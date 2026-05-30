variable "region" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "vpc_azs" {
  type = list(string)
}

variable "vpc_private_subnets" {
  type = list(string)
}

variable "vpc_public_subnets" {
  type = list(string)
}

variable "vpc_enable_nat_gateway" {
  type = bool
}

variable "vpc_single_nat_gateway" {
  type = bool
}

variable "vpc_enable_dns_hostnames" {
  type = bool
}

variable "vpc_enable_dns_support" {
  type = bool
}

variable "vpc_map_public_ip_on_launch" {
  type = bool
}

variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "cluster_authentication_mode" {
  type = string
}

variable "enabled_cluster_log_types" {
  type = list(string)
}

variable "bastion_sg_id" {
  type = string
}

variable "eks_addons" {
  type = any
}

variable "node_capacity_type" {
  type = string
}

variable "node_instance_types" {
  type = list(string)
}

variable "node_ami_type" {
  type = string
}

variable "node_max_size" {
  type = number
}

variable "enable_container_insights" {
  type    = bool
  default = false
}

variable "enable_karpenter" {
  description = "Provision Karpenter and a default EC2NodeClass / NodePool."
  type        = bool
  default     = true
}
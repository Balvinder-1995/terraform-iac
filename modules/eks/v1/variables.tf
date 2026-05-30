variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the cluster. Leave null to use the EKS default for the region."
  type        = string
  default     = null
}

variable "subnet_ids" {
  description = "Subnet IDs for the EKS control plane and worker nodes. Use private subnets in production."
  type        = list(string)
}

variable "enabled_cluster_log_types" {
  description = "Control plane log types to enable (api, audit, authenticator, controllerManager, scheduler)."
  type        = list(string)
}

variable "cluster_authentication_mode" {
  description = "Cluster authentication mode: API, API_AND_CONFIG_MAP, or CONFIG_MAP."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the cluster additional security group."
  type        = string
}

variable "bastion_sg_id" {
  description = "Security group ID of the bastion host allowed to reach the cluster API on port 443."
  type        = string
}

variable "enable_container_insights" {
  description = "Install the amazon-cloudwatch-observability EKS add-on for Container Insights with enhanced observability."
  type        = bool
  default     = true
}

variable "container_insights_addon_version" {
  description = "Version of the amazon-cloudwatch-observability add-on. Leave null to use the latest compatible version."
  type        = string
  default     = null
}

variable "container_insights_configuration_values" {
  description = "Optional JSON configuration for the amazon-cloudwatch-observability add-on."
  type        = string
  default     = null
}

variable "addons" {
  description = "EKS add-ons to install on the cluster. Do not include amazon-cloudwatch-observability when enable_container_insights is true."
  type = map(object({
    addon_version               = optional(string)
    configuration_values        = optional(string)
    resolve_conflicts_on_create = optional(string, "OVERWRITE")
    resolve_conflicts_on_update = optional(string, "OVERWRITE")
    service_account_role_arn    = optional(string)
  }))
  default = {}
}

variable "node_group_name" {
  description = "Suffix for the managed node group IAM role name."
  type        = string
  default     = "default"
}

variable "node_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_capacity_type" {
  description = "Capacity type for nodes: ON_DEMAND or SPOT."
  type        = string
  default     = "ON_DEMAND"
}

variable "node_max_size" {
  description = "Maximum number of worker nodes in the managed node group."
  type        = number
  default     = 3
}

variable "node_ami_type" {
  description = "AMI type for the node group. Leave null for the default EKS-optimized AMI."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources created by this module."
  type        = map(string)
  default     = {}
}

variable "enable_karpenter" {
  
}
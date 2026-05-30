provider "aws" {
  region = var.region
}

# data "aws_eks_cluster" "cluster" {
#   name = var.cluster_name
# }

provider "helm" {
  kubernetes = {
    # host                   = data.aws_eks_cluster.cluster.endpoint
    host = module.eks.cluster_endpoint
    # cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
    cluster_ca_certificate = module.eks.certificate_authority
    exec = {
      api_version = "client.authentication.k8s.io/v1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.name]
    }
  }
}

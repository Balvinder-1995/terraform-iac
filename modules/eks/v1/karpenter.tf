module "karpenter" {
count = var.enable_karpenter ? 1 : 0
version = "~> 21.23"
  source  = "terraform-aws-modules/eks/aws//modules/karpenter"
  cluster_name = var.cluster_name
}


resource "helm_release" "karpenter" {
    count = var.enable_karpenter ? 1 : 0
  name = "karpenter"
  namespace = "kube-system"
  chart = "karpenter"
  repository = "oci://public.ecr.aws/karpenter"

set = [ {
  name = "settings.clusterName"
    value = var.cluster_name
  }, {
    name = "settings.interruptionQueue"
    value = "${var.cluster_name}-interruptionQueue"
  }
]
}
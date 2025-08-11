provider "aws" {
  region = "us-west-2"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"
  name    = "cicd-vpc"
  cidr    = "10.0.0.0/16"
  azs     = ["us-west-2a", "us-west-2b"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]
  enable_nat_gateway = true
  single_nat_gateway = true
  enable_dns_support = true
  enable_dns_hostnames = true
  tags = {
    Project = "cicd-pipeline"
  }
}

module "eks" {
  source          = "terraform-aws-modules/eks/aws"
  version         = "~> 20.0"
  cluster_name    = var.cluster_name
  cluster_version = "1.31"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.private_subnets

  eks_managed_node_groups = {
    default = {
      desired_size = 2
      max_size     = 3
      min_size     = 1
      instance_types = ["t3.medium"]
    }
  }

  tags = {
    Terraform = "true"
    Environment = "dev"
  }
}

resource "kubernetes_cluster_role_binding" "eks_admins_binding" {
  metadata {
    name = "eks-admins-binding"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }
  subject {
    kind      = "Group"
    name      = "eks-admins"
    api_group = "rbac.authorization.k8s.io"
  }
}


module "jenkins" {
  source          = "./jenkins"
  vpc_id          = module.vpc.vpc_id
  subnet_id       = module.vpc.public_subnets[0]
  key_name        = var.key_name
}

resource "aws_eks_access_entry" "jenkins_admin" {
  cluster_name  = "spinnaker-eks-cluster"
  principal_arn = "arn:aws:iam::540607980171:role/jenkins-eks-admin"
  type          = "STANDARD"
}

resource "aws_eks_access_entry" "jenkins_admin_groups" {
  cluster_name  = "spinnaker-eks-cluster"
  principal_arn = "arn:aws:iam::540607980171:role/jenkins-eks-admin"
  kubernetes_groups = ["eks-admins"]

  depends_on = [aws_eks_access_entry.jenkins_admin]
}
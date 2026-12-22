# Policy
data "aws_iam_policy_document" "prometheus_doc" {
    statement {
      sid = "AllowReadingTagsInstancesRegionsFromEC2"
      effect = "Allow"
      actions = ["ec2:DescribeTags", "ec2:DescribeInstances", "ec2:DescribeRegions"]
      resources = ["*"]
    }
    statement {
      sid= "AllowAcrossAccountMateraNonProd"
      effect= "Allow"
      actions = ["sts:AssumeRole"]
      resources = ["arn:aws:iam::934385601246:role/CrossAccountPrometheusRole"]
    }
    statement {
      sid= "AllowAcrossAccountMateraProd"
      effect= "Allow"
      actions = ["sts:AssumeRole"]
      resources = ["arn:aws:iam::449017856916:role/CrossAccountPrometheusRole"]
    }    
      statement {
      sid= "AllowReadingResourcesForTags"
      effect= "Allow"
      actions = ["tag:GetResources"]
      resources = ["*"]
    }
  
}
resource "aws_iam_policy" "prometheus_node" {
  name        = "${data.aws_eks_cluster.cluster.id}-prometheus-policy-${local.workspace.cluster_name}"
  path        = "/"
  description = "Policy for acess nodes "
  policy      = data.aws_iam_policy_document.prometheus_doc.json
}

# Role
data "aws_iam_policy_document" "prometheus_assume_role_doc" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [replace(data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer, "https:/", "arn:aws:iam::${local.workspace.aws.account_id}:oidc-provider")]
    }
    condition {
      test     = "StringEquals"
      variable = "${replace(data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer, "https://", "")}:sub"
      values = [
        "system:serviceaccount:monitoring:kube-prometheus-stack-prometheus",
      ]
    }    
    effect = "Allow"
  }
}


resource "aws_iam_role" "prometheus_iam_role" {
  name               = "${data.aws_eks_cluster.cluster.id}-prometheus-node-${local.workspace.cluster_name}"
  assume_role_policy = data.aws_iam_policy_document.prometheus_assume_role_doc.json
}

resource "aws_iam_role_policy_attachment" "prometheusrole_pol_att" {
  role       = aws_iam_role.prometheus_iam_role.name
  policy_arn = aws_iam_policy.prometheus_node.arn
}

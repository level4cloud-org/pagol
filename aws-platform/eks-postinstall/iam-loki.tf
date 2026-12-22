# Policy
data "aws_iam_policy_document" "loki_s3_doc" {
  statement {
    sid    = "AllowListBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = ["${aws_s3_bucket.loki.arn}"]
  }
  statement {
    sid    = "AllowPutGetObjects"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:PutObjectAcl",
      "s3:GetObject",
      "s3:PutObjectAcl",
      "s3:DeleteObject"
    ]
    resources = ["${aws_s3_bucket.loki.arn}/*"]
  }

}
resource "aws_iam_policy" "loki_s3_policy" {
  name        = "${data.aws_eks_cluster.cluster.id}-loki-s3-policy-${local.workspace.cluster_name}"
  path        = "/"
  description = "Policy for loki s3 "
  policy      = data.aws_iam_policy_document.loki_s3_doc.json
}

# Role
data "aws_iam_policy_document" "loki_s3_assume_role_doc" {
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
        "system:serviceaccount:monitoring:loki",
      ]
    }
    effect = "Allow"
  }
}
resource "aws_iam_role" "loki_s3_iam_role" {
  name               = "${data.aws_eks_cluster.cluster.id}-loki-s3-${local.workspace.cluster_name}"
  assume_role_policy = data.aws_iam_policy_document.loki_s3_assume_role_doc.json
}

resource "aws_iam_role_policy_attachment" "loki_s3_role_pol_att" {
  role       = aws_iam_role.loki_s3_iam_role.name
  policy_arn = aws_iam_policy.loki_s3_policy.arn
}

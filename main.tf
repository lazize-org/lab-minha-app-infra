# Infrastructure of the application, created only by the platform pipeline (gha-infra-apply-<env>).

data "aws_caller_identity" "this" {}

resource "aws_s3_bucket" "data" {
  bucket = "app-minha-app-data-${data.aws_caller_identity.this.account_id}"
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration { status = "Enabled" }
}

data "aws_iam_policy_document" "worker_trust" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

# Application role: prefix app-minha-app-, always with the platform boundary (guardrail).
resource "aws_iam_role" "worker" {
  name                 = "app-minha-app-worker"
  assume_role_policy   = data.aws_iam_policy_document.worker_trust.json
  permissions_boundary = "arn:aws:iam::${data.aws_caller_identity.this.account_id}:policy/platform-workload-boundary"
}

data "aws_iam_policy_document" "worker" {
  statement {
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${aws_s3_bucket.data.arn}/*"]
  }
}

resource "aws_iam_role_policy" "worker" {
  name   = "data"
  role   = aws_iam_role.worker.id
  policy = data.aws_iam_policy_document.worker.json
}

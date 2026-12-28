output "aws_account_id" {
  description = "Current AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "bucket_prefix" {
  description = "Prefix used for all S3 buckets"
  value       = local.bucket_prefix
}

output "landing_bucket" {
  description = "S3 bucket for landing raw order files"
  value       = aws_s3_bucket.retail_devops["landing"].bucket
}

output "artifacts_bucket" {
  description = "S3 bucket for release artifacts and staging markers"
  value       = aws_s3_bucket.retail_devops["artifacts"].bucket
}

output "serving_bucket" {
  description = "S3 bucket for Gold exports and Athena results"
  value       = aws_s3_bucket.retail_devops["serving"].bucket
}

output "github_variables" {
  description = "GitHub Actions variables for S3 buckets"
  value = {
    AWS_REGION       = var.aws_region
    LANDING_BUCKET   = aws_s3_bucket.retail_devops["landing"].bucket
    ARTIFACTS_BUCKET = aws_s3_bucket.retail_devops["artifacts"].bucket
    SERVING_BUCKET   = aws_s3_bucket.retail_devops["serving"].bucket
  }
}
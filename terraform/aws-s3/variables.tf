variable "aws_region" {
  description = "AWS region for retail-devops S3 buckets"
  type        = string
  default     = "us-east-1"
}

variable "bucket_owner_prefix" {
  description = "Prefix required by IAM policy for personal S3 buckets. The bucket name must start with this value."
  type        = string
  default     = "thaonp173"
}

variable "project_name" {
  description = "Project name used in S3 bucket names and tags"
  type        = string
  default     = "retail-devops"
}
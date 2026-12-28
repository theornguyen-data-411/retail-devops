terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

locals {
  bucket_prefix = "${var.bucket_owner_prefix}-${var.project_name}"

  buckets = {
    landing = {
      name              = "${local.bucket_prefix}-landing"
      versioning_status = "Suspended"
    }

    artifacts = {
      name              = "${local.bucket_prefix}-artifacts"
      versioning_status = "Enabled"
    }

    serving = {
      name              = "${local.bucket_prefix}-serving"
      versioning_status = "Suspended"
    }
  }

  common_tags = {
    project = replace(var.project_name, "-", "_")
    owner   = var.bucket_owner_prefix
  }

  landing_folders = toset([
    "orders/",
    "orders/dev/",
    "orders/staging/",
    "orders/prod/"
  ])
}

resource "aws_s3_bucket" "retail_devops" {
  for_each = local.buckets

  bucket = each.value.name

  tags = merge(
    local.common_tags,
    {
      Name = each.value.name
    }
  )
}

resource "aws_s3_bucket_ownership_controls" "retail_devops" {
  for_each = aws_s3_bucket.retail_devops

  bucket = each.value.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "retail_devops" {
  for_each = aws_s3_bucket.retail_devops

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "retail_devops" {
  for_each = aws_s3_bucket.retail_devops

  bucket = each.value.id

  versioning_configuration {
    status = local.buckets[each.key].versioning_status
  }
}

resource "aws_s3_object" "landing_folders" {
  for_each = local.landing_folders

  bucket  = aws_s3_bucket.retail_devops["landing"].bucket
  key     = each.value
  content = ""

  depends_on = [
    aws_s3_bucket_ownership_controls.retail_devops,
    aws_s3_bucket_server_side_encryption_configuration.retail_devops
  ]
}

resource "aws_s3_bucket_lifecycle_configuration" "landing" {
  bucket = aws_s3_bucket.retail_devops["landing"].id

  rule {
    id     = "expire-raw-90d"
    status = "Enabled"

    filter {
      prefix = "orders/"
    }

    expiration {
      days = 90
    }
  }

  depends_on = [
    aws_s3_bucket_versioning.retail_devops
  ]
}
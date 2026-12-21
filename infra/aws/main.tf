terraform {
  required_version = ">= 1.7"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}

variable "project_name" { type = string
  default = "agentic-support-command-center" }
variable "aws_region" { type = string
  default = "us-east-1" }
provider "aws" { region = var.aws_region }

data "aws_caller_identity" "current" {}

resource "aws_kms_key" "data" {
  description             = "Agentic Customer Support Command Center data key"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_s3_bucket" "data" {
  bucket = "${var.project_name}-${data.aws_caller_identity.current.account_id}"
}
resource "aws_s3_bucket_public_access_block" "data" {
  bucket = aws_s3_bucket.data.id
  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_versioning" "data" { bucket = aws_s3_bucket.data.id
  versioning_configuration { status = "Enabled" } }
resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id
  rule { apply_server_side_encryption_by_default { kms_master_key_id = aws_kms_key.data.arn
  sse_algorithm = "aws:kms" } bucket_key_enabled = true }
}

resource "aws_sqs_queue" "dead_letter" { name = "${var.project_name}-dlq"
  kms_master_key_id = aws_kms_key.data.arn }
resource "aws_sqs_queue" "work" {
  name = "${var.project_name}-work"
  kms_master_key_id = aws_kms_key.data.arn
  visibility_timeout_seconds = 180
  redrive_policy = jsonencode({ deadLetterTargetArn = aws_sqs_queue.dead_letter.arn, maxReceiveCount = 5 })
}
resource "aws_dynamodb_table" "state" {
  name = "${var.project_name}-state"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "pk"
  range_key = "sk"
  attribute { name = "pk"
  type = "S" }
  attribute { name = "sk"
  type = "S" }
  point_in_time_recovery { enabled = true }
  server_side_encryption { enabled = true
  kms_key_arn = aws_kms_key.data.arn }
}
resource "aws_ecr_repository" "app" { name = var.project_name
  image_scanning_configuration { scan_on_push = true }
  encryption_configuration { encryption_type = "KMS"
  kms_key = aws_kms_key.data.arn } }
resource "aws_ecs_cluster" "app" { name = var.project_name }
resource "aws_cloudwatch_log_group" "app" { name = "/portfolio/${var.project_name}"
  retention_in_days = 30
  kms_key_id = aws_kms_key.data.arn }

output "bucket" { value = aws_s3_bucket.data.id }
output "queue_url" { value = aws_sqs_queue.work.url }
output "repository_url" { value = aws_ecr_repository.app.repository_url }

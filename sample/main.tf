# ==============================================================================
# Ejemplo Funcional - Módulo Amazon Transcribe
# ==============================================================================
# Este ejemplo despliega:
#   - 2 vocabularios personalizados (médico en es-ES, técnico en en-US)
#   - 1 filtro de vocabulario (datos PII en es-ES)
#   - 1 bucket S3 para datos de Transcribe
#   - 1 rol IAM con permisos de acceso a S3 y CloudWatch
#   - 1 grupo de CloudWatch Logs
#
# IMPORTANTE: Este archivo SOLO contiene la invocación del módulo.
# Las transformaciones de configuración están en sample/locals.tf (PC-IAC-026).
# ==============================================================================

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }

  # Descomentar y configurar para uso real:
  # backend "s3" {
  #   bucket         = "pragma-demo-terraform-state"
  #   key            = "transcribe/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "pragma-demo-terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Client      = var.client
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# ==============================================================================
# Bucket S3 para almacenar vocabularios y datos de entrenamiento
# ==============================================================================

resource "aws_s3_bucket" "transcribe_data" {
  bucket        = "${var.client}-${var.project}-${var.environment}-transcribe-data"
  force_destroy = true

  tags = {
    Name = "${var.client}-${var.project}-${var.environment}-transcribe-data"
  }
}

resource "aws_s3_bucket_versioning" "transcribe_data" {
  bucket = aws_s3_bucket.transcribe_data.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "transcribe_data" {
  bucket = aws_s3_bucket.transcribe_data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "transcribe_data" {
  bucket = aws_s3_bucket.transcribe_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ==============================================================================
# Invocación del Módulo
# ==============================================================================
# CRÍTICO (PC-IAC-026): Este bloque SOLO invoca el módulo consumiendo
# valores transformados desde local.* (definidos en sample/locals.tf).
# NO debe contener bloques locals {} ni configuración inline compleja.
# ==============================================================================

module "transcribe" {
  source = "../"

  providers = {
    aws.project = aws
  }

  # Variables obligatorias de gobernanza
  client      = var.client
  project     = var.project
  environment = var.environment

  # ✅ Consumir configuración transformada desde locals (PC-IAC-026)
  vocabularies       = local.vocabularies_transformed
  vocabulary_filters = local.vocabulary_filters_transformed
  language_models    = local.language_models_transformed

  # IAM
  create_iam_role       = var.create_iam_role
  iam_role_name_suffix  = var.iam_role_name_suffix
  existing_iam_role_arn = var.existing_iam_role_arn
  
  # ✅ Usar lista transformada que incluye el bucket creado en este ejemplo
  iam_s3_bucket_arns = local.iam_s3_bucket_arns_final
  
  iam_additional_policy_arns = var.iam_additional_policy_arns

  # CloudWatch Logging
  enable_cloudwatch_logging     = var.enable_cloudwatch_logging
  cloudwatch_log_retention_days = var.cloudwatch_log_retention_days
  cloudwatch_kms_key_arn        = var.cloudwatch_kms_key_arn

  # Tags
  additional_tags = var.additional_tags
}

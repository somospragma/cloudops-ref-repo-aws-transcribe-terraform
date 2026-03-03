# ==============================================================================
# Data Sources del Ejemplo
# ==============================================================================
# Este archivo contiene data sources para obtener información dinámica
# del entorno AWS, siguiendo PC-IAC-011 (Data Sources solo en Root).
# ==============================================================================

# Información de la región actual
data "aws_region" "current" {}

# Información de la cuenta AWS actual
data "aws_caller_identity" "current" {}

# Información de la partición AWS (aws, aws-cn, aws-us-gov)
data "aws_partition" "current" {}

# --------------------------------------------------------------------------
# Data Sources Opcionales (comentados por defecto)
# --------------------------------------------------------------------------
# Descomentar si se necesita obtener recursos existentes en lugar de crearlos

# # Obtener KMS key existente para cifrado
# data "aws_kms_key" "transcribe" {
#   key_id = "alias/${var.client}-${var.project}-${var.environment}-kms-transcribe"
# }

# # Obtener bucket S3 existente (si no se crea en este ejemplo)
# data "aws_s3_bucket" "transcribe_data" {
#   bucket = "${var.client}-${var.project}-${var.environment}-transcribe-data"
# }

# # Obtener rol IAM existente (si create_iam_role = false)
# data "aws_iam_role" "transcribe" {
#   name = "${var.client}-${var.project}-${var.environment}-transcribe-role"
# }

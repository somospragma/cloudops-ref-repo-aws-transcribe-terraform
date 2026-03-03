# ==============================================================================
# AWS Transcribe - Vocabularios Personalizados
# ==============================================================================
# Recurso: aws_transcribe_vocabulary
# Descripción: Vocabularios personalizados que mejoran la precisión del
#              reconocimiento de voz con términos específicos del dominio
#              (nombres de productos, terminología técnica, jerga, etc.).
# ==============================================================================

resource "aws_transcribe_vocabulary" "this" {
  for_each = var.vocabularies

  provider = aws.project

  vocabulary_name     = local.vocabularies[each.key].name
  language_code       = each.value.language_code
  phrases             = each.value.phrases
  vocabulary_file_uri = each.value.vocabulary_file_uri

  tags = local.vocabularies[each.key].tags
}

# ==============================================================================
# AWS Transcribe - Filtros de Vocabulario
# ==============================================================================
# Recurso: aws_transcribe_vocabulary_filter
# Descripción: Filtros que permiten enmascarar, eliminar o etiquetar palabras
#              específicas en las transcripciones (profanidades, datos sensibles,
#              información personal identificable - PII).
# ==============================================================================

resource "aws_transcribe_vocabulary_filter" "this" {
  for_each = var.vocabulary_filters

  provider = aws.project

  vocabulary_filter_name     = local.vocabulary_filters[each.key].name
  language_code              = each.value.language_code
  words                      = each.value.words
  vocabulary_filter_file_uri = each.value.vocabulary_filter_file_uri

  tags = local.vocabulary_filters[each.key].tags
}

# ==============================================================================
# AWS Transcribe - Modelos de Lenguaje Personalizados
# ==============================================================================
# Recurso: aws_transcribe_language_model
# Descripción: Modelos de lenguaje entrenados con datos específicos del dominio
#              para mejorar significativamente la precisión. Soporta NarrowBand
#              (8kHz - telefonía) y WideBand (16kHz - audio de alta calidad).
# NOTA: El entrenamiento puede tomar varias horas dependiendo del volumen de datos.
# ==============================================================================

resource "aws_transcribe_language_model" "this" {
  for_each = var.language_models

  provider = aws.project

  model_name      = local.language_models[each.key].name
  language_code   = each.value.language_code
  base_model_name = each.value.base_model_name

  input_data_config {
    data_access_role_arn = local.iam_role_arn
    s3_uri               = each.value.training_data_uri
    tuning_data_s3_uri   = each.value.tuning_data_uri
  }

  tags = local.language_models[each.key].tags
}

# ==============================================================================
# IAM - Rol y Política para Amazon Transcribe
# ==============================================================================

resource "aws_iam_role" "transcribe" {
  count = var.create_iam_role ? 1 : 0

  provider = aws.project

  name = local.iam_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowTranscribeAssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "transcribe.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })

  tags = merge(local.default_tags, {
    Name = local.iam_role_name
  })
}

# Política de acceso a S3 para vocabularios y datos de entrenamiento
resource "aws_iam_role_policy" "transcribe_s3" {
  count = var.create_iam_role && length(var.iam_s3_bucket_arns) > 0 ? 1 : 0

  provider = aws.project

  name = "${local.iam_role_name}-s3-policy"
  role = aws_iam_role.transcribe[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowS3ListBuckets"
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = var.iam_s3_bucket_arns
      },
      {
        Sid    = "AllowS3ReadObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion"
        ]
        Resource = [
          for arn in var.iam_s3_bucket_arns : "${arn}/*"
        ]
      }
    ]
  })
}

# Política base: permisos de Transcribe y CloudWatch Logs
resource "aws_iam_role_policy" "transcribe_base" {
  count = var.create_iam_role ? 1 : 0

  provider = aws.project

  name = "${local.iam_role_name}-base-policy"
  role = aws_iam_role.transcribe[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      # Permisos de Transcribe
      [
        {
          Sid    = "AllowTranscribeOperations"
          Effect = "Allow"
          Action = [
            "transcribe:GetVocabulary",
            "transcribe:GetVocabularyFilter",
            "transcribe:GetLanguageModel",
            "transcribe:DescribeLanguageModel",
            "transcribe:ListVocabularies",
            "transcribe:ListVocabularyFilters",
            "transcribe:ListLanguageModels"
          ]
          Resource = "arn:${data.aws_partition.current.partition}:transcribe:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:*"
        }
      ],
      # Permisos de CloudWatch Logs
      var.enable_cloudwatch_logging ? [
        {
          Sid    = "AllowCloudWatchLogs"
          Effect = "Allow"
          Action = [
            "logs:CreateLogStream",
            "logs:PutLogEvents",
            "logs:DescribeLogGroups",
            "logs:DescribeLogStreams"
          ]
          Resource = "arn:${data.aws_partition.current.partition}:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:${local.cloudwatch_log_group_name}:*"
        }
      ] : []
    )
  })
}

# Políticas administradas adicionales
resource "aws_iam_role_policy_attachment" "additional" {
  for_each = var.create_iam_role ? var.iam_additional_policy_arns : {}

  provider = aws.project

  role       = aws_iam_role.transcribe[0].name
  policy_arn = each.value.policy_arn
}

# ==============================================================================
# CloudWatch Logs - Operaciones de Transcribe
# ==============================================================================

resource "aws_cloudwatch_log_group" "transcribe" {
  count = var.enable_cloudwatch_logging ? 1 : 0

  provider = aws.project

  name              = local.cloudwatch_log_group_name
  retention_in_days = var.cloudwatch_log_retention_days
  kms_key_id        = var.cloudwatch_kms_key_arn

  tags = merge(local.default_tags, {
    Name = local.cloudwatch_log_group_name
  })
}

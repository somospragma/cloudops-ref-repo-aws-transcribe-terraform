# ==============================================================================
# Locals - Transformaciones del Ejemplo
# ==============================================================================
# Este archivo centraliza las transformaciones de configuración siguiendo
# el patrón obligatorio de PC-IAC-026:
# terraform.tfvars → variables.tf → data.tf → locals.tf → main.tf → module
# ==============================================================================

locals {
  # Prefijo de gobernanza para el ejemplo
  governance_prefix = "${var.client}-${var.project}-${var.environment}"

  # --------------------------------------------------------------------------
  # Transformación de Vocabularios
  # --------------------------------------------------------------------------
  # Inyectar IDs dinámicos y construir nomenclatura completa
  vocabularies_transformed = {
    for key, config in var.vocabularies : key => merge(config, {
      # Si vocabulary_file_uri está vacío, construir URI dinámico usando el bucket
      vocabulary_file_uri = config.vocabulary_file_uri != null && config.vocabulary_file_uri != "" ? config.vocabulary_file_uri : (config.phrases == null ? "s3://${aws_s3_bucket.transcribe_data.id}/vocabularies/${key}.txt" : null)
    })
  }

  # --------------------------------------------------------------------------
  # Transformación de Filtros de Vocabulario
  # --------------------------------------------------------------------------
  vocabulary_filters_transformed = {
    for key, config in var.vocabulary_filters : key => merge(config, {
      # Si vocabulary_filter_file_uri está vacío, construir URI dinámico
      vocabulary_filter_file_uri = config.vocabulary_filter_file_uri != null && config.vocabulary_filter_file_uri != "" ? config.vocabulary_filter_file_uri : (config.words == null ? "s3://${aws_s3_bucket.transcribe_data.id}/filters/${key}.txt" : null)
    })
  }

  # --------------------------------------------------------------------------
  # Transformación de Modelos de Lenguaje
  # --------------------------------------------------------------------------
  language_models_transformed = {
    for key, config in var.language_models : key => merge(config, {
      # Asegurar que las URIs de entrenamiento usen el bucket correcto
      training_data_uri = config.training_data_uri != "" ? config.training_data_uri : "s3://${aws_s3_bucket.transcribe_data.id}/training/${key}/"
      tuning_data_uri   = config.tuning_data_uri != null && config.tuning_data_uri != "" ? config.tuning_data_uri : null
    })
  }

  # --------------------------------------------------------------------------
  # Configuración de IAM
  # --------------------------------------------------------------------------
  # Inyectar ARN del bucket S3 creado en el ejemplo
  iam_s3_bucket_arns_final = concat(
    var.iam_s3_bucket_arns,
    [aws_s3_bucket.transcribe_data.arn]
  )

  # --------------------------------------------------------------------------
  # Sistema de Etiquetado de 2 Niveles - Pragma CloudOps
  # --------------------------------------------------------------------------
  # Nivel 1: default_tags (aplicadas a todos los recursos)
  # Nivel 2: Name + additional_tags (específicas por recurso)
  # --------------------------------------------------------------------------
  default_tags = merge(
    {
      Client      = var.client
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "cloudops-ref-repo-aws-transcribe-terraform"
    },
    var.additional_tags
  )
}

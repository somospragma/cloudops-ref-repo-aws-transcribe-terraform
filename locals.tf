# ==============================================================================
# Locals - Transformaciones y Convenciones de Nomenclatura
# ==============================================================================

locals {
  # Prefijo base de nomenclatura: {client}-{project}-{environment}
  name_prefix = "${var.client}-${var.project}-${var.environment}"

  # Construcción de nombres de vocabularios
  vocabularies = {
    for key, vocab in var.vocabularies : key => {
      name                = "${local.name_prefix}-transcribe-vocab-${vocab.name_suffix}"
      language_code       = vocab.language_code
      phrases             = vocab.phrases
      vocabulary_file_uri = vocab.vocabulary_file_uri
      tags                = merge(local.default_tags, { Name = "${local.name_prefix}-transcribe-vocab-${vocab.name_suffix}" }, vocab.tags)
    }
  }

  # Construcción de nombres de filtros de vocabulario
  vocabulary_filters = {
    for key, filter in var.vocabulary_filters : key => {
      name                       = "${local.name_prefix}-transcribe-filter-${filter.name_suffix}"
      language_code              = filter.language_code
      words                      = filter.words
      vocabulary_filter_file_uri = filter.vocabulary_filter_file_uri
      tags                       = merge(local.default_tags, { Name = "${local.name_prefix}-transcribe-filter-${filter.name_suffix}" }, filter.tags)
    }
  }

  # Construcción de nombres de modelos de lenguaje
  language_models = {
    for key, model in var.language_models : key => {
      name              = "${local.name_prefix}-transcribe-model-${model.name_suffix}"
      language_code     = model.language_code
      base_model_name   = model.base_model_name
      training_data_uri = model.training_data_uri
      tuning_data_uri   = model.tuning_data_uri
      tags              = merge(local.default_tags, { Name = "${local.name_prefix}-transcribe-model-${model.name_suffix}" }, model.tags)
    }
  }

  # ARN del rol IAM (creado o existente)
  iam_role_arn = var.create_iam_role ? aws_iam_role.transcribe[0].arn : var.existing_iam_role_arn

  # Nombre del rol IAM
  iam_role_name = "${local.name_prefix}-transcribe-${var.iam_role_name_suffix}"

  # Nombre del log group
  cloudwatch_log_group_name = "/aws/transcribe/${local.name_prefix}"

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

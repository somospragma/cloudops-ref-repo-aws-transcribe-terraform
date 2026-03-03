# ==============================================================================
# Outputs - Vocabularios Personalizados
# ==============================================================================

output "vocabulary_arns" {
  description = "Mapa de los ARNs de los vocabularios creados. Clave: nombre lógico, Valor: ARN."
  value = {
    for key, vocab in aws_transcribe_vocabulary.this :
    key => vocab.arn
  }
}

output "vocabulary_ids" {
  description = "Mapa de los IDs de los vocabularios creados. Clave: nombre lógico, Valor: ID."
  value = {
    for key, vocab in aws_transcribe_vocabulary.this :
    key => vocab.id
  }
}

output "vocabulary_download_uris" {
  description = "Mapa de las URIs de descarga de los vocabularios procesados por Transcribe."
  value = {
    for key, vocab in aws_transcribe_vocabulary.this :
    key => vocab.download_uri
  }
}

# ==============================================================================
# Outputs - Filtros de Vocabulario
# ==============================================================================

output "vocabulary_filter_arns" {
  description = "Mapa de los ARNs de los filtros de vocabulario creados. Clave: nombre lógico, Valor: ARN."
  value = {
    for key, filter in aws_transcribe_vocabulary_filter.this :
    key => filter.arn
  }
}

output "vocabulary_filter_ids" {
  description = "Mapa de los IDs de los filtros de vocabulario creados. Clave: nombre lógico, Valor: ID."
  value = {
    for key, filter in aws_transcribe_vocabulary_filter.this :
    key => filter.id
  }
}

# ==============================================================================
# Outputs - Modelos de Lenguaje
# ==============================================================================

output "language_model_arns" {
  description = "Mapa de los ARNs de los modelos de lenguaje creados. Clave: nombre lógico, Valor: ARN."
  value = {
    for key, model in aws_transcribe_language_model.this :
    key => model.arn
  }
}

output "language_model_ids" {
  description = "Mapa de los IDs de los modelos de lenguaje creados. Clave: nombre lógico, Valor: ID."
  value = {
    for key, model in aws_transcribe_language_model.this :
    key => model.id
  }
}

# ==============================================================================
# Outputs - IAM
# ==============================================================================

output "iam_role_arn" {
  description = "ARN del rol IAM creado para Transcribe. Null si create_iam_role es false."
  value       = var.create_iam_role ? aws_iam_role.transcribe[0].arn : null
}

output "iam_role_name" {
  description = "Nombre del rol IAM creado para Transcribe. Null si create_iam_role es false."
  value       = var.create_iam_role ? aws_iam_role.transcribe[0].name : null
}

output "iam_role_id" {
  description = "ID del rol IAM creado para Transcribe. Null si create_iam_role es false."
  value       = var.create_iam_role ? aws_iam_role.transcribe[0].id : null
}

# ==============================================================================
# Outputs - CloudWatch
# ==============================================================================

output "cloudwatch_log_group_name" {
  description = "Nombre del grupo de CloudWatch Logs para Transcribe. Null si enable_cloudwatch_logging es false."
  value       = var.enable_cloudwatch_logging ? aws_cloudwatch_log_group.transcribe[0].name : null
}

output "cloudwatch_log_group_arn" {
  description = "ARN del grupo de CloudWatch Logs. Null si enable_cloudwatch_logging es false."
  value       = var.enable_cloudwatch_logging ? aws_cloudwatch_log_group.transcribe[0].arn : null
}

# ==============================================================================
# Outputs - Metadata
# ==============================================================================

output "name_prefix" {
  description = "Prefijo de nomenclatura utilizado para todos los recursos: {client}-{project}-{environment}."
  value       = local.name_prefix
}

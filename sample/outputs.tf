# ==============================================================================
# Outputs del Ejemplo
# ==============================================================================

output "vocabulary_arns" {
  description = "ARNs de los vocabularios creados."
  value       = module.transcribe.vocabulary_arns
}

output "vocabulary_filter_arns" {
  description = "ARNs de los filtros de vocabulario creados."
  value       = module.transcribe.vocabulary_filter_arns
}

output "iam_role_arn" {
  description = "ARN del rol IAM de Transcribe."
  value       = module.transcribe.iam_role_arn
}

output "cloudwatch_log_group_name" {
  description = "Nombre del grupo de CloudWatch Logs."
  value       = module.transcribe.cloudwatch_log_group_name
}

output "s3_bucket_name" {
  description = "Nombre del bucket S3 para datos de Transcribe."
  value       = aws_s3_bucket.transcribe_data.id
}

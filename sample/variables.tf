# ==============================================================================
# Variables del Ejemplo
# ==============================================================================

variable "aws_region" {
  description = "Región de AWS donde se desplegarán los recursos."
  type        = string
  default     = "us-east-1"
}

variable "client" {
  description = "Nombre del cliente."
  type        = string
}

variable "project" {
  description = "Nombre del proyecto."
  type        = string
}

variable "environment" {
  description = "Ambiente de despliegue."
  type        = string
}

# ==============================================================================
# Variables de Configuración del Módulo
# ==============================================================================

variable "vocabularies" {
  description = "Mapa de vocabularios personalizados."
  type = map(object({
    name_suffix          = string
    language_code        = string
    phrases              = optional(list(string), null)
    vocabulary_file_uri  = optional(string, null)
    tags                 = optional(map(string), {})
  }))
  default = {}
}

variable "vocabulary_filters" {
  description = "Mapa de filtros de vocabulario."
  type = map(object({
    name_suffix                = string
    language_code              = string
    words                      = optional(list(string), null)
    vocabulary_filter_file_uri = optional(string, null)
    tags                       = optional(map(string), {})
  }))
  default = {}
}

variable "language_models" {
  description = "Mapa de modelos de lenguaje personalizados."
  type = map(object({
    name_suffix       = string
    language_code     = string
    base_model_name   = string
    training_data_uri = string
    tuning_data_uri   = optional(string, null)
    tags              = optional(map(string), {})
  }))
  default = {}
}

variable "create_iam_role" {
  description = "Indica si se debe crear un rol IAM."
  type        = bool
  default     = true
}

variable "existing_iam_role_arn" {
  description = "ARN de un rol IAM existente."
  type        = string
  default     = null
}

variable "iam_role_name_suffix" {
  description = "Sufijo para el nombre del rol IAM."
  type        = string
  default     = "role"
}

variable "iam_s3_bucket_arns" {
  description = "Lista de ARNs de buckets S3 adicionales."
  type        = list(string)
  default     = []
}

variable "iam_additional_policy_arns" {
  description = "Mapa de ARNs de políticas IAM administradas adicionales."
  type = map(object({
    policy_arn = string
  }))
  default = {}
}

variable "enable_cloudwatch_logging" {
  description = "Indica si se debe crear un grupo de CloudWatch Logs."
  type        = bool
  default     = true
}

variable "cloudwatch_log_retention_days" {
  description = "Número de días de retención de los logs."
  type        = number
  default     = 90
}

variable "cloudwatch_kms_key_arn" {
  description = "ARN de la llave KMS para cifrar los logs."
  type        = string
  default     = null
}

variable "additional_tags" {
  description = "Mapa de etiquetas adicionales."
  type        = map(string)
  default     = {}
}

# ==============================================================================
# Variables Obligatorias - Pragma CloudOps
# ==============================================================================

variable "client" {
  description = "Nombre del cliente. Utilizado en la convención de nomenclatura {client}-{project}-{environment}-{type}-{key}"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.client))
    error_message = "El nombre del cliente solo puede contener letras minúsculas, números y guiones."
  }
}

variable "project" {
  description = "Nombre del proyecto. Utilizado en la convención de nomenclatura {client}-{project}-{environment}-{type}-{key}"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project))
    error_message = "El nombre del proyecto solo puede contener letras minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Ambiente de despliegue. Utilizado en la convención de nomenclatura {client}-{project}-{environment}-{type}-{key}"
  type        = string

  validation {
    condition     = contains(["dev", "stg", "pdn", "qa", "sandbox"], var.environment)
    error_message = "El ambiente debe ser uno de: dev, stg, pdn, qa, sandbox."
  }
}

# ==============================================================================
# Variables - Vocabularios Personalizados
# ==============================================================================

variable "vocabularies" {
  description = "Mapa de vocabularios personalizados de Amazon Transcribe. Permiten mejorar la precisión del reconocimiento de voz proporcionando términos específicos del dominio."
  type = map(object({
    name_suffix          = string
    language_code        = string
    phrases              = optional(list(string), null)
    vocabulary_file_uri  = optional(string, null)
    tags                 = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.vocabularies :
      contains([
        "af-ZA", "ar-AE", "ar-SA", "da-DK", "de-CH", "de-DE", "en-AB", "en-AU",
        "en-GB", "en-IE", "en-IN", "en-NZ", "en-US", "en-WL", "en-ZA", "es-ES",
        "es-US", "fa-IR", "fr-CA", "fr-FR", "he-IL", "hi-IN", "id-ID", "it-IT",
        "ja-JP", "ko-KR", "ms-MY", "nl-NL", "pt-BR", "pt-PT", "ru-RU", "ta-IN",
        "te-IN", "th-TH", "tr-TR", "vi-VN", "zh-CN", "zh-TW"
      ], v.language_code)
    ])
    error_message = "El language_code debe ser un código de idioma válido de Amazon Transcribe (ej: en-US, es-ES, pt-BR)."
  }

  validation {
    condition = alltrue([
      for k, v in var.vocabularies :
      (v.phrases != null && v.vocabulary_file_uri == null) || (v.phrases == null && v.vocabulary_file_uri != null)
    ])
    error_message = "Cada vocabulario debe especificar 'phrases' o 'vocabulary_file_uri', pero no ambos."
  }

  validation {
    condition = alltrue([
      for k, v in var.vocabularies :
      can(regex("^[a-zA-Z0-9_.-]+$", v.name_suffix))
    ])
    error_message = "El name_suffix solo puede contener letras, números, puntos, guiones bajos y guiones."
  }
}

# ==============================================================================
# Variables - Filtros de Vocabulario
# ==============================================================================

variable "vocabulary_filters" {
  description = "Mapa de filtros de vocabulario de Amazon Transcribe. Permiten enmascarar, eliminar o etiquetar palabras específicas en las transcripciones (ej: profanidades, datos sensibles)."
  type = map(object({
    name_suffix                 = string
    language_code               = string
    words                       = optional(list(string), null)
    vocabulary_filter_file_uri  = optional(string, null)
    tags                        = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.vocabulary_filters :
      (v.words != null && v.vocabulary_filter_file_uri == null) || (v.words == null && v.vocabulary_filter_file_uri != null)
    ])
    error_message = "Cada filtro debe especificar 'words' o 'vocabulary_filter_file_uri', pero no ambos."
  }

  validation {
    condition = alltrue([
      for k, v in var.vocabulary_filters :
      can(regex("^[a-zA-Z0-9_.-]+$", v.name_suffix))
    ])
    error_message = "El name_suffix solo puede contener letras, números, puntos, guiones bajos y guiones."
  }
}

# ==============================================================================
# Variables - Modelos de Lenguaje Personalizados
# ==============================================================================

variable "language_models" {
  description = "Mapa de modelos de lenguaje personalizados de Amazon Transcribe. Permiten entrenar modelos con datos específicos del dominio para mejorar la precisión de transcripción."
  type = map(object({
    name_suffix         = string
    language_code       = string
    base_model_name     = string
    training_data_uri   = string
    tuning_data_uri     = optional(string, null)
    tags                = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.language_models :
      contains(["NarrowBand", "WideBand"], v.base_model_name)
    ])
    error_message = "El base_model_name debe ser NarrowBand (8kHz, telefonía) o WideBand (16kHz, audio de alta calidad)."
  }

  validation {
    condition = alltrue([
      for k, v in var.language_models :
      can(regex("^[a-zA-Z0-9_.-]+$", v.name_suffix))
    ])
    error_message = "El name_suffix solo puede contener letras, números, puntos, guiones bajos y guiones."
  }
}

# ==============================================================================
# Variables IAM
# ==============================================================================

variable "create_iam_role" {
  description = "Indica si se debe crear un rol IAM para que Transcribe acceda a S3 (necesario para vocabularios vía URI y modelos de lenguaje). Si es false, se debe proporcionar existing_iam_role_arn."
  type        = bool
  default     = true
}

variable "existing_iam_role_arn" {
  description = "ARN de un rol IAM existente para Transcribe. Solo se usa cuando create_iam_role es false."
  type        = string
  default     = null
}

variable "iam_role_name_suffix" {
  description = "Sufijo para el nombre del rol IAM. Se construye como {client}-{project}-{environment}-transcribe-{suffix}."
  type        = string
  default     = "role"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.iam_role_name_suffix))
    error_message = "El sufijo del rol IAM solo puede contener letras minúsculas, números y guiones."
  }
}

variable "iam_s3_bucket_arns" {
  description = "Lista de ARNs de buckets S3 a los que el rol IAM de Transcribe necesita acceder (para vocabularios, filtros y datos de entrenamiento)."
  type        = list(string)
  default     = []
}

variable "iam_additional_policy_arns" {
  description = "Mapa de ARNs de políticas IAM administradas adicionales para adjuntar al rol de Transcribe."
  type = map(object({
    policy_arn = string
  }))
  default = {}
}

# ==============================================================================
# Variables de Logging y Monitoreo
# ==============================================================================

variable "enable_cloudwatch_logging" {
  description = "Indica si se debe crear un grupo de CloudWatch Logs para registrar las operaciones de Transcribe."
  type        = bool
  default     = true
}

variable "cloudwatch_log_retention_days" {
  description = "Número de días de retención de los logs en CloudWatch."
  type        = number
  default     = 90

  validation {
    condition = contains(
      [0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653],
      var.cloudwatch_log_retention_days
    )
    error_message = "El valor de retención debe ser uno de los valores válidos de CloudWatch Logs."
  }
}

variable "cloudwatch_kms_key_arn" {
  description = "ARN de la llave KMS para cifrar los logs de CloudWatch. Si no se especifica, se usa el cifrado por defecto."
  type        = string
  default     = null
}

# ==============================================================================
# Variables de Etiquetado
# ==============================================================================

variable "additional_tags" {
  description = "Mapa de etiquetas adicionales para aplicar a todos los recursos del módulo, además de las default_tags."
  type        = map(string)
  default     = {}
}

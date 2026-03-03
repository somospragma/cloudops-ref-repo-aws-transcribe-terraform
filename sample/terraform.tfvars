# ==============================================================================
# Valores de Ejemplo - Módulo Amazon Transcribe
# ==============================================================================
# Este archivo contiene la configuración declarativa del ejemplo.
# Siguiendo PC-IAC-026, los valores complejos se declaran aquí y se
# transforman en sample/locals.tf antes de pasarse al módulo.
# ==============================================================================

# --- Variables obligatorias Pragma CloudOps ---
aws_region  = "us-east-1"
client      = "pragma"
project     = "ia-eva"
environment = "dev"

# --- Vocabularios Personalizados ---
# Configuración base sin URIs hardcodeadas (se construyen en locals.tf)
vocabularies = {
  medico = {
    name_suffix   = "medico"
    language_code = "es-ES"
    phrases = [
      "electrocardiograma",
      "ecocardiografía",
      "hemoglobina glicosilada",
      "resonancia magnética nuclear",
      "tomografía axial computarizada",
      "angioplastia coronaria",
      "tromboembolismo pulmonar",
      "insuficiencia cardíaca congestiva",
      "hipertensión arterial sistémica",
      "diabetes mellitus tipo dos"
    ]
    vocabulary_file_uri = null  # Se construirá dinámicamente si es necesario
    tags = {
      Domain = "healthcare"
    }
  }
  tecnico = {
    name_suffix   = "technical"
    language_code = "en-US"
    phrases = [
      "Kubernetes",
      "Terraform",
      "microservices",
      "containerization",
      "CI/CD pipeline",
      "load balancer",
      "auto scaling group",
      "infrastructure as code",
      "serverless architecture",
      "API gateway"
    ]
    vocabulary_file_uri = null
    tags = {
      Domain = "technology"
    }
  }
}

# --- Filtros de Vocabulario ---
vocabulary_filters = {
  pii_filter = {
    name_suffix   = "pii"
    language_code = "es-ES"
    words = [
      "cédula",
      "contraseña",
      "tarjeta",
      "cuenta bancaria",
      "número de seguro"
    ]
    vocabulary_filter_file_uri = null
    tags = {
      Purpose = "pii-filtering"
    }
  }
}

# --- Modelos de Lenguaje Personalizados ---
# Comentado por defecto (requiere datos de entrenamiento en S3)
language_models = {}

# --- IAM ---
create_iam_role      = true
iam_role_name_suffix = "role"
existing_iam_role_arn = null

# iam_s3_bucket_arns se construye dinámicamente en locals.tf
# para incluir el bucket creado en este ejemplo
iam_s3_bucket_arns = []

iam_additional_policy_arns = {}

# --- CloudWatch Logging ---
enable_cloudwatch_logging     = true
cloudwatch_log_retention_days = 30
cloudwatch_kms_key_arn        = null

# --- Tags adicionales ---
additional_tags = {
  Team       = "cloudops"
  CostCenter = "engineering"
}

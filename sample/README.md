# Ejemplo Funcional - Módulo Amazon Transcribe

## Descripción

Este ejemplo despliega una configuración funcional del módulo de Amazon Transcribe que incluye:

- **2 vocabularios personalizados**: `medico` (es-ES con terminología médica) y `technical` (en-US con terminología técnica/cloud).
- **1 filtro de vocabulario**: `pii` (es-ES para enmascarar datos sensibles como cédula, contraseña, tarjeta).
- **1 bucket S3**: con versionamiento, cifrado KMS y bloqueo de acceso público para datos de Transcribe.
- **1 rol IAM**: con permisos de acceso a S3 y CloudWatch Logs.
- **1 grupo de CloudWatch Logs**: con retención de 30 días.

## Estructura del Ejemplo (PC-IAC-026)

Este ejemplo sigue el patrón obligatorio de transformación definido en PC-IAC-026:

```
terraform.tfvars → variables.tf → data.tf → locals.tf → main.tf → module
```

### Flujo de Datos

1. **terraform.tfvars**: Configuración declarativa base sin IDs hardcodeados
2. **variables.tf**: Definición de tipos de las variables
3. **data.tf**: Consulta de recursos existentes (región, cuenta, etc.)
4. **locals.tf**: Transformaciones e inyección de IDs dinámicos
5. **main.tf**: Invocación del módulo consumiendo `local.*`

### Ejemplo de Transformación

```hcl
# terraform.tfvars (configuración base)
vocabularies = {
  medico = {
    name_suffix   = "medico"
    language_code = "es-ES"
    phrases       = ["electrocardiograma", ...]
    vocabulary_file_uri = null  # Se construirá dinámicamente
  }
}

# locals.tf (transformación)
locals {
  vocabularies_transformed = {
    for key, config in var.vocabularies : key => merge(config, {
      # Inyectar URI dinámico si es necesario
      vocabulary_file_uri = config.vocabulary_file_uri != null ? 
        config.vocabulary_file_uri : 
        "s3://${aws_s3_bucket.transcribe_data.id}/vocabularies/${key}.txt"
    })
  }
}

# main.tf (consumo)
module "transcribe" {
  source       = "../"
  vocabularies = local.vocabularies_transformed  # ← Usa local.*
}
```

## Pre-requisitos

- Terraform >= 1.0
- AWS CLI configurado con credenciales válidas
- Permisos IAM para crear recursos de Transcribe, IAM, S3 y CloudWatch

## Uso

```bash
# Inicializar Terraform
terraform init

# Revisar el plan de ejecución
terraform plan

# Aplicar la configuración
terraform apply

# Probar una transcripción con el vocabulario (ejemplo AWS CLI)
aws transcribe start-transcription-job \
  --transcription-job-name "test-job-001" \
  --language-code "es-ES" \
  --media MediaFileUri=s3://pragma-ia-eva-dev-transcribe-data/audio/sample.wav \
  --output-bucket-name "pragma-ia-eva-dev-transcribe-data" \
  --settings VocabularyName=pragma-ia-eva-dev-transcribe-vocab-medico,VocabularyFilterName=pragma-ia-eva-dev-transcribe-filter-pii,VocabularyFilterMethod=mask

# Destruir los recursos cuando ya no se necesiten
terraform destroy
```

## Resultado Esperado

Después de aplicar, se crearán los siguientes recursos:

- Vocabulario: `pragma-ia-eva-dev-transcribe-vocab-medico` (es-ES)
- Vocabulario: `pragma-ia-eva-dev-transcribe-vocab-technical` (en-US)
- Filtro: `pragma-ia-eva-dev-transcribe-filter-pii` (es-ES)
- Rol IAM: `pragma-ia-eva-dev-transcribe-role`
- Log Group: `/aws/transcribe/pragma-ia-eva-dev`
- Bucket S3: `pragma-ia-eva-dev-transcribe-data`


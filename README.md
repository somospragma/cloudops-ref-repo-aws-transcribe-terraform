# cloudops-ref-repo-aws-transcribe-terraform

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0-623CE4?logo=terraform)](https://www.terraform.io/)
[![AWS Provider](https://img.shields.io/badge/AWS_Provider-%3E%3D5.0-FF9900?logo=amazon-aws)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## 1. Descripción

Módulo de referencia IaC (Infrastructure as Code) con Terraform para el aprovisionamiento de **Amazon Transcribe** en AWS, siguiendo las convenciones y estándares del equipo CloudOps de Pragma.

Amazon Transcribe es un servicio de reconocimiento automático de voz (ASR) que convierte audio hablado en texto escrito. Este módulo permite crear y gestionar:

- **Vocabularios Personalizados** (`aws_transcribe_vocabulary`): Listas de términos específicos del dominio que mejoran la precisión del reconocimiento (terminología médica, legal, técnica, nombres propios, acrónimos).
- **Filtros de Vocabulario** (`aws_transcribe_vocabulary_filter`): Listas de palabras para enmascarar, eliminar o etiquetar en las transcripciones (profanidades, datos PII, información sensible).
- **Modelos de Lenguaje** (`aws_transcribe_language_model`): Modelos entrenados con datos propios del dominio para mejorar significativamente la precisión. Soporta NarrowBand (8kHz - telefonía) y WideBand (16kHz - audio de alta calidad).
- **Rol IAM**: Con políticas de menor privilegio para acceso a S3 y CloudWatch.
- **CloudWatch Logs**: Grupo de logs con retención configurable y cifrado KMS opcional.

## 2. Arquitectura

```
┌──────────────────────────────────────────────────────────────────────────┐
│                            AWS Account                                    │
│                                                                           │
│  ┌──────────────────────────────────────────────────────────────────┐    │
│  │                    Módulo Transcribe                               │    │
│  │                                                                    │    │
│  │  ┌────────────────────────────┐  ┌─────────────────────────────┐ │    │
│  │  │  Vocabularios              │  │  Filtros de Vocabulario      │ │    │
│  │  │  ┌──────────────────────┐  │  │  ┌───────────────────────┐  │ │    │
│  │  │  │ vocab-medico (es-ES) │  │  │  │ filter-pii (es-ES)    │  │ │    │
│  │  │  │ vocab-tech (en-US)   │  │  │  │ filter-profanity      │  │ │    │
│  │  │  │ vocab-legal (es-ES)  │  │  │  │ filter-custom         │  │ │    │
│  │  │  └──────────────────────┘  │  │  └───────────────────────┘  │ │    │
│  │  └────────────────────────────┘  └─────────────────────────────┘ │    │
│  │                                                                    │    │
│  │  ┌────────────────────────────┐  ┌─────────────────────────────┐ │    │
│  │  │  Modelos de Lenguaje       │  │  IAM                        │ │    │
│  │  │  ┌──────────────────────┐  │  │  ┌───────────────────────┐  │ │    │
│  │  │  │ NarrowBand (8kHz)    │  │  │  │  Role                  │  │ │    │
│  │  │  │ WideBand (16kHz)     │  │  │  │  + Base Policy (Logs)  │  │ │    │
│  │  │  │ Training data → S3   │  │  │  │  + S3 Access Policy    │  │ │    │
│  │  │  └──────────────────────┘  │  │  └───────────────────────┘  │ │    │
│  │  └────────────────────────────┘  └─────────────────────────────┘ │    │
│  │                                                                    │    │
│  │  ┌────────────────────────────────────────────────────────────┐   │    │
│  │  │  CloudWatch Logs                                            │   │    │
│  │  │  /aws/transcribe/{client}-{project}-{env}                   │   │    │
│  │  │  Retención configurable + cifrado KMS opcional              │   │    │
│  │  └────────────────────────────────────────────────────────────┘   │    │
│  └──────────────────────────────────────────────────────────────────┘    │
│                                                                           │
│  ┌────────────────┐    Audio    ┌──────────────┐   Texto                 │
│  │  S3 (audio)    │ ─────────► │  Transcribe   │ ──────────► Resultado  │
│  │  + vocab       │            │  + vocab       │                        │
│  │  + training    │            │  + filter      │                        │
│  └────────────────┘            │  + model       │                        │
│                                 └──────────────┘                         │
└──────────────────────────────────────────────────────────────────────────┘
```

## 3. Pre-requisitos

- **Terraform** >= 1.0
- **AWS Provider** >= 5.0
- **AWS CLI** configurado con credenciales válidas
- **Permisos IAM** para crear:
  - `transcribe:CreateVocabulary`, `transcribe:CreateVocabularyFilter`, `transcribe:CreateLanguageModel`, `transcribe:TagResource`
  - `iam:CreateRole`, `iam:PutRolePolicy`, `iam:AttachRolePolicy`, `iam:PassRole`
  - `logs:CreateLogGroup`
  - `s3:GetObject`, `s3:ListBucket` (si se usan vocabularios desde S3 o modelos de lenguaje)
- (Opcional) **Bucket S3** con vocabularios o datos de entrenamiento
- (Opcional) **pre-commit** para validación automática local

## 4. Convenciones de Nomenclatura

Todos los recursos siguen el patrón estándar de Pragma CloudOps:

```
{client}-{project}-{environment}-{type}-{key}
```

| Recurso | Ejemplo de nombre |
|---|---|
| Vocabulario | `pragma-demo-dev-transcribe-vocab-medico` |
| Filtro de Vocabulario | `pragma-demo-dev-transcribe-filter-pii` |
| Modelo de Lenguaje | `pragma-demo-dev-transcribe-model-callcenter` |
| IAM Role | `pragma-demo-dev-transcribe-role` |
| Log Group | `/aws/transcribe/pragma-demo-dev` |

## 5. Estructura del Módulo

```
cloudops-ref-repo-aws-transcribe-terraform/
├── main.tf                   # Recursos: Vocabulary, Filter, LanguageModel, IAM, CW
├── variables.tf              # Variables con validaciones
├── outputs.tf                # Outputs descriptivos
├── locals.tf                 # Transformaciones de nomenclatura
├── data.tf                   # Data sources (region, account, partition)
├── providers.tf              # Nota sobre configuración del provider
├── versions.tf               # Versiones de Terraform y providers
├── backend.tf                # Nota sobre configuración del backend
├── tags.tf                   # Sistema de etiquetado de 2 niveles
├── README.md                 # Esta documentación
├── CHANGELOG.md              # Historial de cambios (Keep a Changelog)
├── .gitignore                # Exclusiones de Git
├── .terraform-docs.yml       # Configuración de terraform-docs
├── .pre-commit-config.yaml   # Hooks de pre-commit
└── sample/                   # Ejemplo funcional completo
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── terraform.tfvars
    └── README.md
```

## 6. Uso

### Uso básico - Vocabulario inline

```hcl
module "transcribe" {
  source = "git::https://github.com/somospragma/cloudops-ref-repo-aws-transcribe-terraform.git?ref=v1.0.0"

  client      = "pragma"
  project     = "myapp"
  environment = "dev"

  vocabularies = {
    medico = {
      name_suffix   = "medico"
      language_code = "es-ES"
      phrases       = ["electrocardiograma", "ecocardiografía", "hemoglobina glicosilada"]
    }
  }
}
```

### Uso intermedio - Vocabulario + Filtro PII

```hcl
module "transcribe" {
  source = "git::https://github.com/somospragma/cloudops-ref-repo-aws-transcribe-terraform.git?ref=v1.0.0"

  client      = "pragma"
  project     = "callcenter"
  environment = "pdn"

  vocabularies = {
    productos = {
      name_suffix   = "productos"
      language_code = "es-ES"
      phrases       = ["Pragma Cloud", "CloudOps", "DevSecOps", "SRE"]
    }
  }

  vocabulary_filters = {
    pii = {
      name_suffix   = "pii"
      language_code = "es-ES"
      words         = ["cédula", "contraseña", "tarjeta", "cuenta bancaria"]
    }
    profanity = {
      name_suffix   = "profanity"
      language_code = "es-ES"
      words         = ["palabra1", "palabra2", "palabra3"]
    }
  }
}
```

### Uso avanzado - Vocabulario desde S3 + Modelo de Lenguaje

```hcl
module "transcribe" {
  source = "git::https://github.com/somospragma/cloudops-ref-repo-aws-transcribe-terraform.git?ref=v1.0.0"

  client      = "pragma"
  project     = "callcenter"
  environment = "pdn"

  vocabularies = {
    legal = {
      name_suffix         = "legal"
      language_code       = "es-ES"
      vocabulary_file_uri = "s3://my-bucket/transcribe/vocabularies/legal-terms.txt"
    }
  }

  language_models = {
    callcenter = {
      name_suffix       = "callcenter"
      language_code     = "es-ES"
      base_model_name   = "NarrowBand"
      training_data_uri = "s3://my-bucket/transcribe/training-data/"
      tuning_data_uri   = "s3://my-bucket/transcribe/tuning-data/"
    }
  }

  create_iam_role    = true
  iam_s3_bucket_arns = ["arn:aws:s3:::my-bucket"]

  enable_cloudwatch_logging     = true
  cloudwatch_log_retention_days = 365
  cloudwatch_kms_key_arn        = "arn:aws:kms:us-east-1:123456789012:key/my-key-id"

  additional_tags = {
    Team       = "platform"
    CostCenter = "engineering"
  }
}
```

### Con rol IAM existente

```hcl
module "transcribe" {
  source = "git::https://github.com/somospragma/cloudops-ref-repo-aws-transcribe-terraform.git?ref=v1.0.0"

  client      = "pragma"
  project     = "myapp"
  environment = "dev"

  vocabularies = {
    custom = {
      name_suffix   = "custom"
      language_code = "en-US"
      phrases       = ["Pragma", "CloudOps"]
    }
  }

  create_iam_role       = false
  existing_iam_role_arn = "arn:aws:iam::123456789012:role/my-existing-transcribe-role"
}
```

## 7. Variables

| Variable | Tipo | Requerida | Default | Descripción |
|---|---|---|---|---|
| `client` | `string` | ✅ | - | Nombre del cliente |
| `project` | `string` | ✅ | - | Nombre del proyecto |
| `environment` | `string` | ✅ | - | Ambiente: `dev`, `stg`, `pdn`, `qa`, `sandbox` |
| `vocabularies` | `map(object)` | No | `{}` | Mapa de vocabularios personalizados |
| `vocabulary_filters` | `map(object)` | No | `{}` | Mapa de filtros de vocabulario |
| `language_models` | `map(object)` | No | `{}` | Mapa de modelos de lenguaje |
| `create_iam_role` | `bool` | No | `true` | Crear rol IAM |
| `existing_iam_role_arn` | `string` | No | `null` | ARN de rol existente |
| `iam_role_name_suffix` | `string` | No | `"role"` | Sufijo del nombre del rol |
| `iam_s3_bucket_arns` | `list(string)` | No | `[]` | ARNs de buckets S3 accesibles |
| `iam_additional_policy_arns` | `map(object)` | No | `{}` | Políticas administradas adicionales |
| `enable_cloudwatch_logging` | `bool` | No | `true` | Habilitar logging |
| `cloudwatch_log_retention_days` | `number` | No | `90` | Días de retención |
| `cloudwatch_kms_key_arn` | `string` | No | `null` | ARN KMS para cifrado |
| `additional_tags` | `map(string)` | No | `{}` | Tags adicionales |

### Estructura de `vocabularies`

```hcl
vocabularies = {
  key = {
    name_suffix         = string           # Sufijo para el nombre (requerido)
    language_code       = string           # Código de idioma (requerido) ej: "es-ES", "en-US"
    phrases             = list(string)     # Lista de términos (conflicta con vocabulary_file_uri)
    vocabulary_file_uri = string           # URI S3 del archivo de vocabulario
    tags                = {}               # Tags específicas
  }
}
```

### Estructura de `vocabulary_filters`

```hcl
vocabulary_filters = {
  key = {
    name_suffix                = string           # Sufijo para el nombre (requerido)
    language_code              = string           # Código de idioma (requerido)
    words                      = list(string)     # Lista de palabras (conflicta con file_uri)
    vocabulary_filter_file_uri = string           # URI S3 del archivo de filtro
    tags                       = {}               # Tags específicas
  }
}
```

### Estructura de `language_models`

```hcl
language_models = {
  key = {
    name_suffix       = string           # Sufijo para el nombre (requerido)
    language_code     = string           # Código de idioma (requerido)
    base_model_name   = string           # "NarrowBand" (8kHz) o "WideBand" (16kHz)
    training_data_uri = string           # URI S3 de datos de entrenamiento (requerido)
    tuning_data_uri   = string           # URI S3 de datos de afinamiento (opcional)
    tags              = {}               # Tags específicas
  }
}
```

## 8. Outputs

| Output | Descripción |
|---|---|
| `vocabulary_arns` | Mapa de ARNs de vocabularios |
| `vocabulary_ids` | Mapa de IDs de vocabularios |
| `vocabulary_download_uris` | Mapa de URIs de descarga (post-procesamiento) |
| `vocabulary_filter_arns` | Mapa de ARNs de filtros |
| `vocabulary_filter_ids` | Mapa de IDs de filtros |
| `language_model_arns` | Mapa de ARNs de modelos de lenguaje |
| `language_model_ids` | Mapa de IDs de modelos de lenguaje |
| `iam_role_arn` | ARN del rol IAM |
| `iam_role_name` | Nombre del rol IAM |
| `iam_role_id` | ID del rol IAM |
| `cloudwatch_log_group_name` | Nombre del log group |
| `cloudwatch_log_group_arn` | ARN del log group |
| `name_prefix` | Prefijo de nomenclatura |

## 9. Seguridad

Este módulo implementa las siguientes prácticas de seguridad:

- **Principio de menor privilegio**: El rol IAM solo tiene permisos de lectura a los buckets S3 configurados y operaciones de consulta de Transcribe.
- **Condición SourceAccount**: El rol IAM incluye `aws:SourceAccount` para prevenir el problema del "confused deputy".
- **Separación de políticas**: Política base (Transcribe + Logs) separada de la política de S3, que solo se crea si hay buckets configurados.
- **Cifrado**: Soporte para cifrado KMS en CloudWatch Logs.
- **Validación de idiomas**: Los 38 códigos de idioma soportados por Transcribe están validados en las variables.
- **Exclusión mutua**: Validación que previene configurar `phrases` y `vocabulary_file_uri` simultáneamente.
- **Tags de trazabilidad**: Todos los recursos incluyen tags de `Client`, `Project`, `Environment` y `ManagedBy`.

## 10. Ejemplo Funcional

El directorio `sample/` contiene un ejemplo funcional con vocabularios médicos y técnicos, filtro PII, y un bucket S3 con cifrado. Para ejecutarlo:

```bash
cd sample/
terraform init
terraform plan
terraform apply
```

Consultar [sample/README.md](sample/README.md) para más detalles.

## 11. Configuración del Backend

**IMPORTANTE:** Este es un módulo de referencia. El backend NO se configura aquí para mantener la reutilización.

El backend debe configurarse en el proyecto que consume este módulo o en el directorio `sample/` para pruebas.

### Ejemplo de configuración del backend (en el proyecto consumidor):

```hcl
terraform {
  backend "s3" {
    bucket         = "{client}-{project}-terraform-state"
    key            = "transcribe/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "{client}-{project}-terraform-locks"
    encrypt        = true
  }
}
```

### Requisitos del backend:
- ✅ Usar S3 con cifrado habilitado (`encrypt = true`)
- ✅ Configurar bloqueo de estado (DynamoDB o `use_lockfile`)
- ✅ Seguir la nomenclatura estándar para el bucket
- ✅ Usar una key específica por módulo/dominio

Consultar **PC-IAC-008** para más detalles sobre la gestión del estado.

## 12. Versionamiento

Este módulo sigue [Semantic Versioning 2.0.0](https://semver.org/):

- **MAJOR**: Cambios incompatibles (breaking changes)
- **MINOR**: Nuevas funcionalidades compatibles hacia atrás
- **PATCH**: Correcciones de errores compatibles hacia atrás

Consultar [CHANGELOG.md](CHANGELOG.md) para el historial completo de cambios.

## 13. Cumplimiento con Reglas PC-IAC

Este módulo cumple al 100% con las 26 reglas de gobernanza PC-IAC de Pragma CloudOps:

### Reglas Críticas Implementadas

| Regla | Descripción | Cumplimiento |
|-------|-------------|--------------|
| **PC-IAC-001** | Estructura de Módulo | ✅ 100% - Todos los archivos obligatorios presentes |
| **PC-IAC-002** | Variables | ✅ 100% - Tipificación explícita, validaciones, uso de `map(object)` |
| **PC-IAC-003** | Nomenclatura Estándar | ✅ 100% - Patrón `{client}-{project}-{environment}-{type}-{key}` |
| **PC-IAC-004** | Etiquetas (Tagging) | ✅ 100% - Sistema de 2 niveles implementado |
| **PC-IAC-005** | Providers (Alias) | ✅ 100% - Alias `aws.project` configurado |
| **PC-IAC-006** | Versiones | ✅ 100% - Pinning estricto `>= 5.0, < 6.0` |
| **PC-IAC-007** | Outputs | ✅ 100% - Outputs granulares (ARNs, IDs) |
| **PC-IAC-008** | Backend | ✅ 100% - Correctamente omitido en módulo |
| **PC-IAC-009** | Tipos y Lógica en Locals | ✅ 100% - Transformaciones centralizadas |
| **PC-IAC-010** | For_Each | ✅ 100% - Uso consistente de `for_each` |
| **PC-IAC-011** | Data Sources | ✅ 100% - Solo en módulo raíz |
| **PC-IAC-012** | Estructuras en Locals | ✅ 100% - Bloque único, bien organizado |
| **PC-IAC-016** | Manejo de Secretos | ✅ 100% - Sin secretos hardcodeados |
| **PC-IAC-020** | Seguridad (Hardenizado) | ✅ 100% - Menor privilegio, SourceAccount |
| **PC-IAC-023** | Responsabilidad Única | ✅ 100% - Solo recursos de Transcribe/IAM/CW |
| **PC-IAC-026** | Patrón sample/ | ✅ 100% - Flujo tfvars → locals → module |

### Características de Seguridad

- **Principio de menor privilegio**: Rol IAM con permisos mínimos necesarios
- **Condición SourceAccount**: Previene el problema del "confused deputy"
- **Políticas separadas**: Base (Transcribe + Logs) y S3 (solo si hay buckets)
- **Cifrado opcional**: Soporte para KMS en CloudWatch Logs
- **Validaciones exhaustivas**: 38 códigos de idioma validados, exclusión mutua de parámetros

### Patrón de Transformación (PC-IAC-026)

El directorio `sample/` implementa el patrón obligatorio:

```
terraform.tfvars → variables.tf → data.tf → locals.tf → main.tf → module
     (config)        (tipos)     (consulta)  (transform)  (invoca)
```

Consultar [sample/README.md](sample/README.md) para detalles del patrón.

### Documentación de Reglas

Para más información sobre las reglas PC-IAC, consultar:
- [Repositorio de Reglas PC-IAC](https://github.com/somospragma/cloudops-ref-repo-mcp-iac-rules)
- Servidor MCP: `pragma-mcp-server-prod-aws`

## 14. Autores y Contribución

**Equipo CloudOps - Pragma SA**

Para contribuir:

1. Crear un branch desde `main`: `feature/mi-mejora`
2. Implementar los cambios siguiendo las [reglas IaC de Pragma CloudOps](https://github.com/somospragma/cloudops-ref-repo-mcp-iac-rules)
3. Validar con el servidor MCP IaC Rules
4. Actualizar `CHANGELOG.md`
5. Crear un Pull Request hacia `main`

---

> Este módulo ha sido desarrollado siguiendo los estándares de Pragma CloudOps, garantizando una implementación segura, escalable y optimizada que cumple con todas las políticas de la organización. Pragma CloudOps recomienda revisar este código con su equipo de infraestructura antes de implementarlo en producción.
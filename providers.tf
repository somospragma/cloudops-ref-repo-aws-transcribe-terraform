# ==============================================================================
# Provider Configuration
# ==============================================================================
# Este módulo requiere un provider AWS configurado con alias 'aws.project'.
# El provider se pasa desde el módulo raíz mediante el bloque `providers`.
#
# Ejemplo de uso desde el módulo raíz:
#   provider "aws" {
#     region = "us-east-1"
#     alias  = "principal"
#   }
#
#   module "transcribe" {
#     source = "./modules/cloudops-ref-repo-aws-transcribe-terraform"
#     
#     providers = {
#       aws.project = aws.principal  # ← Inyección del provider
#     }
#     
#     client      = "pragma"
#     project     = "myapp"
#     environment = "dev"
#     ...
#   }
# ==============================================================================

# No se declara el provider aquí - se inyecta desde el módulo consumidor
# siguiendo PC-IAC-005 (Providers con Alias).

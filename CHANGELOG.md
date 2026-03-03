# Changelog

Todos los cambios notables en este módulo serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/),
y este proyecto adhiere a [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-02-22

### Added

- Recurso `aws_transcribe_vocabulary` con soporte para múltiples vocabularios vía `for_each`.
- Soporte para vocabularios inline (`phrases`) y desde S3 (`vocabulary_file_uri`).
- Validación de 38 códigos de idioma soportados por Amazon Transcribe.
- Recurso `aws_transcribe_vocabulary_filter` para enmascarar/eliminar palabras sensibles.
- Soporte para filtros inline (`words`) y desde S3 (`vocabulary_filter_file_uri`).
- Recurso `aws_transcribe_language_model` para modelos de lenguaje personalizados.
- Soporte para modelos NarrowBand (8kHz) y WideBand (16kHz).
- Rol IAM con políticas de menor privilegio y condición `aws:SourceAccount`.
- Política de acceso a S3 configurable para vocabularios y datos de entrenamiento.
- Política base con permisos de Transcribe y CloudWatch Logs.
- Grupo de CloudWatch Logs con retención configurable y cifrado KMS opcional.
- Variables obligatorias `client`, `project`, `environment` con validaciones.
- Sistema de etiquetado de 2 niveles (default_tags + Name + additional_tags).
- Convención de nomenclatura `{client}-{project}-{environment}-transcribe-{type}-{key}`.
- Directorio `sample/` con ejemplo funcional completo (vocabulario médico + filtro PII).
- Configuración de `terraform-docs` y `pre-commit`.
- README.md con 12 secciones obligatorias según reglas Pragma CloudOps.

[Unreleased]: https://github.com/somospragma/cloudops-ref-repo-aws-transcribe-terraform/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/somospragma/cloudops-ref-repo-aws-transcribe-terraform/releases/tag/v1.0.0

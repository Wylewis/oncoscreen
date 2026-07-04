# STATE — Estado real del proyecto

> Actualizar al final de cada sesión de trabajo. Este archivo refleja lo que EXISTE, no lo que está planeado (eso vive en PROJECT_PLAN.md). Si algo no está aquí marcado como hecho, no está hecho.

**Última actualización:** 2026-07-04

## Fase actual

**Fase 0.1 — Scaffolding: PENDIENTE (no iniciada).**

No existe todavía código, estructura de repositorio (`oncoscreen/`), `pyproject.toml`, Makefile, pre-commit config, configs de Hydra, MLflow local, ni DVC init.

## Qué existe hoy en el repo

- Documentación fundacional: [PROJECT_PLAN.md](../PROJECT_PLAN.md), [BUSINESS_CONTEXT.md](../BUSINESS_CONTEXT.md), [DATASETS.md](../DATASETS.md), [SYSTEM_PROMPT.md](../SYSTEM_PROMPT.md).
- Sistema de memoria del proyecto: [CLAUDE.md](../CLAUDE.md) (índice + system prompt), este archivo, [DECISIONS.md](DECISIONS.md).
- `.gitignore` con `.obsidian/` excluido.

## Qué NO existe todavía

- Ningún directorio `src/oncoscreen/`, `configs/`, `data/`, `reports/`, `tests/`, `notebooks/`.
- Ningún dataset descargado (Fase 0.2).
- Ningún manifiesto (`master_manifest.parquet`), EDA, preprocesamiento, split, baseline o demo (Fases 0.3–0.8).
- No hay repositorio git inicializado (verificar antes de asumir historial).

## Próximo paso

Iniciar **Fase 0.1 — Scaffolding** según [PROJECT_PLAN.md](../PROJECT_PLAN.md) §4–5: estructura de repo, `pyproject.toml`, Makefile, pre-commit, config raíz de Hydra, MLflow local, DVC init. DoD: `make setup` instala todo; `pytest` corre (aunque con tests triviales); linters pasan.

## Bloqueadores / pendientes de decisión

Ninguno conocido.

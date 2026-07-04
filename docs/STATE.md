# STATE — Estado real del proyecto

> Actualizar al final de cada sesión de trabajo. Este archivo refleja lo que EXISTE, no lo que está planeado (eso vive en PROJECT_PLAN.md). Si algo no está aquí marcado como hecho, no está hecho.

**Última actualización:** 2026-07-04

## Fase actual

**Fase 0.1 — Scaffolding: COMPLETADA.** Fase 0.2 (descarga de datasets) es el próximo paso, no iniciada.

## Qué existe hoy en el repo

- Documentación fundacional: [PROJECT_PLAN.md](../PROJECT_PLAN.md), [BUSINESS_CONTEXT.md](../BUSINESS_CONTEXT.md), [DATASETS.md](../DATASETS.md), [SYSTEM_PROMPT.md](../SYSTEM_PROMPT.md).
- Sistema de memoria del proyecto: [CLAUDE.md](../CLAUDE.md) (índice + system prompt), este archivo, [DECISIONS.md](DECISIONS.md).
- Repositorio git inicializado (rama `main`), con commit inicial de la documentación.
- Scaffold de Fase 0.1:
  - `pyproject.toml` (Python 3.11+, build backend hatchling, stack completo de PROJECT_PLAN.md §3 declarado como dependencia, config de ruff/black/mypy/pytest).
  - `Makefile` con targets `setup`, `download` (parametrizado por `DATASET=`), `eda`, `train`, `test`, `lint`.
  - `.pre-commit-config.yaml` con hooks de ruff, black y mypy.
  - `configs/config.yaml` — config raíz de Hydra (seed, paths de datos, `mlflow.tracking_uri` local); `configs/datasets/` y `configs/model/` existen vacíos (`.gitkeep`), a llenar en Fases 0.2+.
  - DVC inicializado (`dvc init` corrido; `.dvc/` versionado en git).
  - Estructura `src/oncoscreen/{data/{download,ingest},eda,preprocessing,models,training,evaluation,serving}` con `__init__.py`; `data/manifest.py` y `data/splits.py` existen como archivos vacíos (contenido real es Fase 0.3 y 0.6).
  - `data/{raw,interim,processed}`, `reports/{eda,figures}`, `notebooks/` como directorios vacíos (`.gitkeep`), su contenido real está gitignored.
  - `tests/test_smoke.py` — test trivial (`assert True`).
  - `README.md` mínimo apuntando a CLAUDE.md/docs/STATE.md.
- `.gitignore` actualizado: `.obsidian/`, `.venv/`, caches de Python, `mlruns/`, `outputs/`, contenido de `data/{raw,interim,processed}`.
- Verificado localmente (venv ligero `.venv/` con solo pytest/ruff/black/mypy/pre-commit/dvc, sin las dependencias ML pesadas — ver nota de bloqueador abajo): `pytest` pasa (1 test), `ruff check`, `black --check` y `mypy` pasan sin errores, `pre-commit install` corrido.

## Qué NO existe todavía

- Ningún dataset descargado (Fase 0.2). Los módulos bajo `src/oncoscreen/data/download/` están vacíos (solo `__init__.py`).
- Ningún manifiesto (`master_manifest.parquet`), EDA, preprocesamiento, split, baseline o demo (Fases 0.3–0.8).
- **`make setup` completo (con las dependencias ML pesadas: torch, monai, SimpleITK, lungmask, pylidc, etc.) NO se ha ejecutado.** El disco de esta máquina tenía ~6GB libres al momento del scaffolding; instalar el stack completo es riesgoso sin más espacio. Se instaló un venv mínimo (solo dev tools + dvc) para verificar que pytest/linters funcionan. Antes de la Fase 0.2, correr `make setup` completo en una máquina/entorno con espacio suficiente (o liberar espacio en esta).
- No se ha corrido `pre-commit run --all-files` (los hooks descargan sus propios entornos la primera vez, lo cual también pesa; no se hizo por la misma razón de espacio).

## Próximo paso

Iniciar **Fase 0.2 — Descarga de datasets** según [PROJECT_PLAN.md](../PROJECT_PLAN.md): implementar un downloader por dataset en `src/oncoscreen/data/download/`, empezando por IQ-OTH/NCCD (más liviano). Antes: resolver el espacio en disco y correr `make setup` completo.

## Bloqueadores / pendientes de decisión

- **Espacio en disco limitado (~6GB libres)** en la máquina de desarrollo actual. Bloquea instalar el stack ML completo (torch/monai/etc.) y descargar datasets pesados (LIDC ~124GB, LUNA16 ~60GB). Necesita resolverse (más disco o almacenamiento externo) antes de Fase 0.2.

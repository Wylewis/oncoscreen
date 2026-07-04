# OncoScreen — Project Plan (Fase 0: Data Foundation & Baseline)

> Documento maestro para Claude Code. Define **qué** construimos, **en qué orden**, y **cómo se ve "terminado"** en cada etapa. Este plan cubre la Fase 0 (datos + EDA + baseline demostrable). Las fases posteriores (fine-tuning por clínica, federated learning) se referencian pero no se implementan aquí.

## 0. TL;DR para el agente

Estás construyendo el **data foundation y un baseline funcional** de un sistema de detección asistida de cáncer pulmonar por imagen (CADe/CADx). El objetivo de esta fase NO es el mejor modelo del mundo: es (1) tener 3–5 datasets públicos descargados, entendidos y normalizados a un esquema común, con EDA reproducible, y (2) un baseline entrenable que produzca una predicción sobre un CT/imagen que podamos demostrar a una clínica. Prioriza **reproducibilidad, código limpio y un pipeline de datos sólido** por encima de la métrica.

## 1. Objetivo de negocio (resumen — ver BUSINESS_CONTEXT.md para detalle)

Producto genérico de detección temprana de cáncer pulmonar para mostrar a clínicas ("tenemos algo funcional, queremos aplicarlo en su clínica y afinarlo con sus datos"). Arranca en Bolivia, escala país por país en LatAm. El foso es un modelo calibrado a población latinoamericana vía fine-tuning por clínica + federated learning. Esta fase produce el "algo funcional" que abre la puerta.

## 2. Principios de ingeniería (no negociables)

1. **Reproducibilidad total.** Todo corre desde scripts + config. Semillas fijas. Nada de pasos manuales no documentados. Un `make setup && make eda` debe funcionar de cero.
2. **Config-driven.** Rutas, hiperparámetros y flags en archivos YAML (Hydra o OmegaConf), nunca hardcodeados.
3. **Esquema de datos unificado.** Los 5 datasets tienen formatos distintos (DICOM 3D, MHD/RAW, NIfTI, JPG/PNG 2D). Se normalizan a un **manifiesto común** (un `master_manifest.parquet`) antes de cualquier modelado.
4. **CADe/CADx asistido, nunca diagnóstico autónomo.** Toda salida es "sospecha + score", el radiólogo decide. Esto afecta métricas (priorizar sensibilidad) y el diseño de la demo.
5. **Separación estricta de splits por paciente.** Nunca slices del mismo paciente en train y test. Fuga de datos = proyecto muerto.
6. **Todo se loggea.** MLflow para experimentos; los EDA generan reportes versionados en `reports/`.

## 3. Stack técnico

| Capa | Herramienta | Nota |
|---|---|---|
| Lenguaje | Python 3.11+ | |
| Framework ML | PyTorch + **MONAI** | MONAI para todo lo de imagen médica 3D |
| Imagen médica | pydicom, SimpleITK, nibabel, dcm2niix | lectura DICOM/MHD/NIfTI |
| Segmentación pulmón | lungmask (U-Net preentrenado) | recorte de ROI |
| Datos/EDA | pandas, polars, numpy, matplotlib, seaborn | |
| Config | Hydra / OmegaConf | config-driven |
| Tracking | MLflow | experimentos + registro de modelos |
| Versionado datos | DVC | los datos versionados son parte de la auditoría |
| Descarga | tcia_utils, kaggle API, requests, zenodo_get | por dataset |
| Testing | pytest | tests de los data loaders y transforms |
| Calidad | ruff + black + mypy | pre-commit hooks |

## 4. Estructura de repositorio objetivo

```
oncoscreen/
├── README.md
├── pyproject.toml
├── Makefile                    # setup, download, eda, train, test
├── .pre-commit-config.yaml
├── configs/
│   ├── config.yaml             # config raíz (Hydra)
│   ├── datasets/               # una config por dataset
│   └── model/                  # configs de baseline
├── data/                       # (gitignored, gestionado por DVC)
│   ├── raw/                    # descargas crudas por dataset
│   ├── interim/                # normalizado a NIfTI + manifiestos parciales
│   └── processed/              # master_manifest.parquet + patches/tensores
├── src/oncoscreen/
│   ├── data/
│   │   ├── download/           # un módulo por dataset (ver DATASETS.md)
│   │   ├── ingest/             # DICOM/MHD/NIfTI → esquema común
│   │   ├── manifest.py         # construye master_manifest
│   │   └── splits.py           # splits por-paciente estratificados
│   ├── eda/                    # notebooks + scripts de EDA
│   ├── preprocessing/          # resample, HU windowing, lungmask, patching
│   ├── models/                 # baseline detección + clasificación
│   ├── training/               # loops, MLflow
│   ├── evaluation/             # FROC, AUC, calibración
│   └── serving/                # (fase posterior) FastAPI + inferencia
├── reports/
│   ├── eda/                    # salidas del EDA (figuras + markdown por dataset)
│   └── figures/
├── tests/
└── notebooks/                  # exploración (no fuente de verdad)
```

## 5. Fases del proyecto (con Definition of Done)

### Fase 0.1 — Scaffolding
Montar la estructura de repo, `pyproject.toml`, Makefile, pre-commit, config raíz de Hydra, MLflow local, DVC init.
**DoD:** `make setup` instala todo; `pytest` corre (aunque sea con tests triviales); linters pasan.

### Fase 0.2 — Descarga de datasets
Implementar un downloader por dataset (ver DATASETS.md para fuentes, licencias y métodos). Cada uno idempotente, con checksum y registro de licencia.
**DoD:** `make download DATASET=<nombre>` deja los datos crudos en `data/raw/<nombre>/` con un `SOURCE.md` que registra URL, licencia y fecha. Descargas parciales/reanudables para los datasets grandes (LIDC/LUNA son decenas de GB).

### Fase 0.3 — Ingesta y esquema unificado
Convertir cada dataset a un formato interno común: volúmenes/slices a NIfTI cuando aplique, y un manifiesto por dataset con columnas estandarizadas:
`patient_id, study_id, series_id, dataset, modality, path, label_type, label, nodule_coords, spacing, shape, source_format, license`.
Fusionar en `data/processed/master_manifest.parquet`.
**DoD:** existe `master_manifest.parquet`; un script valida que no haya paths rotos y que las etiquetas estén en un vocabulario común (mapear malignidad 1–5 de LIDC, clases normal/benigno/maligno de IQ-OTH, etc. a un esquema documentado en `DATASETS.md`).

### Fase 0.4 — EDA unificado
EDA por dataset **y** comparativo entre datasets. Ver §6 para el checklist exacto.
**DoD:** `make eda` regenera `reports/eda/` con un markdown + figuras por dataset y un `reports/eda/CROSS_DATASET.md` con el análisis comparativo y las decisiones de armonización.

### Fase 0.5 — Preprocesamiento
Pipeline reproducible: resample a spacing isotrópico, HU windowing (ventana pulmonar), segmentación de pulmón (lungmask) para ROI, extracción de patches alrededor de nódulos (para CADx) y preparación de volúmenes (para CADe). Cache en `data/processed/`.
**DoD:** `make preprocess` produce tensores/patches listos; transforms cubiertos por tests; un notebook muestra ejemplos antes/después.

### Fase 0.6 — Splits
Splits por-paciente, estratificados por label y por dataset, con opción de hold-out de un dataset entero para validación de generalización (out-of-distribution).
**DoD:** `splits.py` genera `train/val/test` reproducibles; test verifica cero fuga de `patient_id` entre splits.

### Fase 0.7 — Baseline
Dos baselines: (a) **CADx** clasificador (benigno/maligno) sobre patches — el más rápido a demostrar; (b) **CADe** detección de nódulos sobre LUNA16 usando el bundle de MONAI/nnDetection como punto de partida. Empezar por (a).
**DoD:** entrenamiento reproducible loggeado en MLflow; métricas reportadas (AUC + sensibilidad@especificidad para CADx; FROC para CADe); un script `predict.py` toma una imagen y devuelve score + (para CADe) coords.

### Fase 0.8 — Demo mínima
Un script/servicio simple: entra una imagen (slice o volumen), sale la predicción con overlay/score. No necesita ser bonito; necesita **funcionar end-to-end** para mostrar a una clínica.
**DoD:** `predict.py --input <archivo>` produce una visualización con la región marcada y el score.

## 6. Checklist de EDA (Fase 0.4 — crítico)

Por cada dataset:
- Conteos: nº de pacientes, estudios, series, slices, nódulos. Distribución de clases/etiquetas.
- Metadatos de imagen: spacing (x,y,z), slice thickness, dimensiones, fabricante/modelo de escáner, kVp, distribución de HU.
- Calidad: scans corruptos, máscaras de pulmón ausentes, slices faltantes, duplicados.
- Etiquetas: distribución de malignidad (LIDC 1–5), acuerdo entre lectores (LIDC tiene 4 radiólogos — cuantificar concordancia), balance de clases.
- Nódulos: distribución de tamaños (diámetro), ubicación, nº por scan.
- Visualización: muestras representativas de cada clase, montajes de slices, histogramas de HU.

Comparativo (CROSS_DATASET.md):
- Diferencias de spacing/thickness/escáner entre datasets → **domain shift esperado** (documentarlo, es el argumento para fine-tuning local).
- Reconciliación de esquemas de etiquetas: cómo se mapea cada uno al vocabulario común.
- Solapamiento/duplicación (LUNA16 es subconjunto de LIDC — no contar dos veces; LUNA25 deriva de NLST).
- Recomendación de qué datasets usar para train, cuál reservar para validación OOD, y por qué.
- Riesgos de sesgo: todos son poblaciones no-latinoamericanas (Iraq, US, EU) → refuerza la tesis de negocio.

## 7. Qué NO hacer en esta fase
- No perseguir SOTA ni tunear hiperparámetros exhaustivamente. Baseline honesto y reproducible primero.
- No implementar federated learning ni multi-tenancy todavía (fase posterior; solo dejar el código estructurado para no bloquearlo).
- No tocar datos de pacientes reales de ninguna clínica (aún no los tenemos; todo es público).
- No prometer "diagnóstico" en ninguna salida, log o demo. Siempre "sospecha asistida + score".

## 8. Orden de ejecución sugerido para el agente
1. Lee BUSINESS_CONTEXT.md y DATASETS.md completos antes de escribir código.
2. Fase 0.1 scaffolding → commit.
3. Empieza por el dataset más ligero (IQ-OTH/NCCD, son imágenes 2D en Kaggle) para tener el pipeline end-to-end rápido, luego suma los pesados (LIDC/LUNA).
4. Construye ingesta + manifiesto incrementalmente, dataset por dataset.
5. EDA a medida que cada dataset entra; el comparativo al final.
6. Preprocesamiento → splits → baseline CADx → demo.
7. Detección CADe (LUNA16) como segundo baseline si el tiempo lo permite.

Cada fase termina en un commit con mensaje descriptivo y, si aplica, actualización del README con el estado.

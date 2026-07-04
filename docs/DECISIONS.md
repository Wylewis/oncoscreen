# DECISIONS — Decisiones ya tomadas

> Registro de decisiones de producto/negocio/arquitectura ya cerradas, para no reabrir debates. Una línea por decisión con su porqué. Añadir nuevas al final de la sección correspondiente cuando se tomen durante el desarrollo. Fuente: PROJECT_PLAN.md, BUSINESS_CONTEXT.md, DATASETS.md, SYSTEM_PROMPT.md (2026-07-04).

## Negocio y estrategia de mercado

- **Land-and-expand país por país, empezando por Bolivia.** Porqué: campo de pruebas de bajo riesgo para validar el bucle completo (integración → inferencia → feedback → fine-tuning → mejora medible) antes de mercados grandes/regulatoriamente duros (Brasil/ANVISA, México/COFEPRIS).
- **"Trato de datos" con la primera clínica de cada mercado:** instalación del modelo base a cambio de que sus casos entrenen una versión calibrada a su población. Porqué: la clínica gana un modelo mejor para sus pacientes; nosotros ganamos el dataset regional que es el foso competitivo.
- **El foso competitivo es fine-tuning por sitio + federated learning, no el algoritmo.** Porqué: players globales (Optellum, Sybil) ya tienen mejor modelo/FDA/CE pero no priorizan LatAm; competir en "mejor modelo genérico" no es defendible, competir en calibración poblacional + presencia + datos regionales sí.
- **Nunca usar la palabra "diagnóstico"; siempre "detección asistida / sospecha + score".** Porqué: requisito regulatorio (dispositivo médico) y de responsabilidad legal — el radiólogo decide, el sistema asiste.
- **Sensibilidad > especificidad como prioridad de métrica y diseño.** Porqué: en cáncer pulmonar el error costoso es el falso negativo (decir "sano" a alguien con cáncer); mejor sobre-detectar y dejar que el radiólogo filtre.

## Enfoque técnico CADe/CADx

- **Construir dos baselines separados: CADx (clasificación benigno/maligno sobre patches) y CADe (detección de nódulos).** Porqué: son problemas distintos (clasificación vs. localización) con métricas distintas (AUC/sensibilidad@especificidad vs. FROC); CADx es más rápido de demostrar.
- **Empezar por CADx antes que CADe.** Porqué: pipeline más simple end-to-end (2D, IQ-OTH/NCCD) sirve para tener algo demostrable rápido; CADe (LUNA16 + MONAI/nnDetection) como segundo baseline si el tiempo alcanza.
- **Esquema de datos unificado (`master_manifest.parquet`) obligatorio antes de cualquier modelado.** Porqué: los 5 datasets tienen formatos distintos (DICOM 3D, MHD/RAW, NIfTI, JPG/PNG 2D); sin normalización previa no se puede entrenar ni comparar de forma consistente, y además es la base técnica para que sumar una clínica/país nueva sea trivial (escalabilidad regional).
- **Separación estricta de splits por paciente, verificada con test.** Porqué: fuga de datos entre train/test invalida cualquier métrica reportada — "sagrado" según SYSTEM_PROMPT.md.
- **Domain shift se mide y documenta explícitamente (spacing, escáner, distribución HU, prevalencia).** Porqué: los datasets públicos son de poblaciones no-latinoamericanas; cuantificar el shift es la evidencia central que sustenta la venta de fine-tuning local a cada clínica.

## Datasets elegidos

- **5 datasets seleccionados: LIDC-IDRI, LUNA16, LUNA25, IQ-OTH/NCCD, NLST (este último opcional/diferido).** Porqué: cubren 3D DICOM/MHD/NIfTI y 2D JPG/PNG, con etiquetas de malignidad graduada, detección FROC-estándar y clasificación ligera — variedad suficiente para EDA comparativo y domain-shift.
- **Empezar por IQ-OTH/NCCD (2D, liviano, vía Kaggle) para tener el pipeline end-to-end funcionando rápido.** Porqué: es el dataset más accesible y pequeño; valida el flujo completo antes de invertir en los datasets pesados (LIDC/LUNA, decenas de GB).
- **LIDC-IDRI + LUNA16 como núcleo de entrenamiento serio.** Porqué: LUNA16 aporta el protocolo FROC estándar para detección; LIDC aporta las etiquetas de malignidad 1–5 para CADx.
- **LUNA16 tratado como subconjunto de LIDC-IDRI, nunca contado dos veces.** Porqué: LUNA16 es curación de LIDC (excluye slice thickness >2.5mm); contarlo aparte duplicaría scans en el manifiesto y sesgaría el EDA.
- **NLST diferido, no bloquea la Fase 0.** Porqué: requiere solicitud de acceso aprobada por NCI (no es descarga directa) y no tiene anotaciones de lesión, solo outcome; su valor (validación con desenlace real) no es crítico para el baseline inicial.
- **Reservar un dataset entero como hold-out OOD (candidato: IQ-OTH/NCCD o LUNA25).** Porqué: medir generalización fuera de distribución es la prueba concreta del domain shift que justifica el fine-tuning por clínica.

## Stack técnico

- **Python 3.11+ con PyTorch + MONAI como framework de deep learning.** Porqué: MONAI está especializado en imagen médica 3D (transforms, arquitecturas, bundles pre-entrenados como el de detección de nódulos LUNA).
- **pydicom, SimpleITK, nibabel, dcm2niix para I/O de imagen médica.** Porqué: cobertura necesaria para los tres formatos de origen (DICOM, MHD/RAW, NIfTI) sin reescribir parsers propios.
- **`pylidc` para parsear anotaciones XML de LIDC-IDRI en vez de un parser propio.** Porqué: TCIA lo recomienda explícitamente; evita reinventar el manejo de la estructura de anotaciones de 4 radiólogos.
- **`lungmask` (U-Net preentrenado) para segmentación pulmonar / recorte de ROI.** Porqué: evita entrenar un segmentador propio para una tarea ya resuelta y estándar en el dominio.
- **Hydra/OmegaConf para toda configuración (rutas, hiperparámetros, flags), nunca hardcodeado.** Porqué: config-driven es principio no negociable del proyecto — permite escalar a nuevas clínicas/países sin reescribir el pipeline.
- **MLflow para tracking de experimentos.** Porqué: reproducibilidad y trazabilidad de auditoría (el proyecto se diseña asumiendo revisión regulatoria futura).
- **DVC para versionado de datos.** Porqué: los datos versionados son parte de la auditoría, no solo el código.
- **ruff + black + mypy con pre-commit hooks.** Porqué: estándar de calidad de código no negociable, exigido por SYSTEM_PROMPT.md.
- **Estructura de repo objetivo fijada de antemano (`src/oncoscreen/{data,eda,preprocessing,models,training,evaluation,serving}`, `configs/`, `data/{raw,interim,processed}`, `reports/`).** Porqué: define de una vez el esquema que separa ingesta/preprocesamiento/modelado/serving, alineado con las fases 0.1–0.8 del plan.

## Decisiones de scaffolding (Fase 0.1, 2026-07-04)

- **`hatchling` como build backend de `pyproject.toml`, layout `src/`.** Porqué: estándar simple y sin configuración extra para un paquete instalable en modo editable; el layout `src/` evita imports accidentales del código sin instalar.
- **`dcm2niix` no se declara como dependencia pip.** Porqué: es un binario compilado (C++), no un paquete Python estándar; se documenta en README como dependencia de sistema (conda-forge/apt) para cuando se necesite conversión DICOM→NIfTI fuera de pydicom/SimpleITK/nibabel.
- **`make setup` completo (con torch/monai/etc.) diferido; solo se instaló un venv mínimo con dev tools + dvc para verificar Fase 0.1.** Porqué: la máquina de desarrollo tenía ~6GB de disco libre al momento del scaffolding; instalar el stack ML completo (torch, monai, SimpleITK, lungmask, pylidc...) es riesgoso sin más espacio. Ver docs/STATE.md para el bloqueador pendiente.
- **`data/`, `mlruns/`, `.venv/`, `outputs/` y caches (`__pycache__`, `.mypy_cache`, `.ruff_cache`, `.pytest_cache`) van en `.gitignore`; solo se versionan `.gitkeep` en los directorios de datos vacíos.** Porqué: los datos se gestionan vía DVC, no git; los experimentos/tracking y entornos virtuales son artefactos locales reproducibles, no fuente de verdad.

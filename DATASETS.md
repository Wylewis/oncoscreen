# OncoScreen — Datasets de Cáncer Pulmonar

> Fuentes reales, públicas, para descargar, analizar (EDA) y normalizar. Claude Code: implementa un downloader por dataset en `src/oncoscreen/data/download/`. Cada uno debe registrar su licencia en un `SOURCE.md` dentro de `data/raw/<dataset>/`. Verifica siempre los términos vigentes al descargar.

## Resumen y rol de cada dataset

| # | Dataset | Modalidad | Tamaño aprox. | Etiquetas | Rol en el proyecto |
|---|---|---|---|---|---|
| 1 | **LIDC-IDRI** | CT 3D (DICOM) | ~1,018 scans, ~124 GB | Nódulos anotados por 4 radiólogos + malignidad 1–5 | Núcleo CADe + CADx; etiqueta rica de malignidad |
| 2 | **LUNA16** | CT 3D (MHD/RAW) | 888 scans, ~60 GB | Nódulos ≥3mm (consenso ≥3/4), framework FROC | Benchmark estándar de detección |
| 3 | **LUNA25** | CT 3D (NIfTI) | derivado de NLST, ~miles | Nódulos, reto 2025 | Detección moderna; validación adicional |
| 4 | **IQ-OTH/NCCD** | CT 2D (JPG/PNG en Kaggle) | ~1,190 slices / 110 casos | 3 clases: normal / benigno / maligno | Pipeline end-to-end rápido; clasificación ligera |
| 5 | **NLST** (opcional/pesado) | CT 3D (DICOM) | ~26,000 participantes | Outcome real de cáncer (con seguimiento) | Validación con desenlace real; requiere solicitud |

**Nota de solapamiento (crítico para el EDA):** LUNA16 es un subconjunto curado de LIDC-IDRI (mismos scans, slice thickness ≤2.5mm). LUNA25 deriva de NLST. NO cuentes los mismos scans dos veces al fusionar. El manifiesto debe rastrear la procedencia para deduplicar por `series_id`/`patient_id`.

**Recomendación de uso:**
- Arranca por **IQ-OTH/NCCD** (2D, liviano, Kaggle) para tener el pipeline completo funcionando rápido.
- **LIDC-IDRI + LUNA16** son el núcleo de entrenamiento serio (usa LUNA16 para el protocolo FROC estándar, LIDC para las etiquetas de malignidad de CADx).
- **LUNA25** como set de detección adicional / validación.
- Reserva **un dataset entero como hold-out OOD** (p.ej. IQ-OTH/NCCD o LUNA25) para medir generalización — esto demuestra el domain shift que justifica el fine-tuning local.

---

## 1. LIDC-IDRI (Lung Image Database Consortium)

- **Qué es:** el dataset de referencia. ~1,018 casos de CT torácico en DICOM, con anotaciones de 4 radiólogos en un proceso de dos fases. Cada nódulo ≥3mm tiene características incluida **malignidad graduada 1–5** (1 benigno, 5 alta malignidad) — oro para CADx.
- **Fuente:** The Cancer Imaging Archive (TCIA). Página de la colección: `https://www.cancerimagingarchive.net/collection/lidc-idri/`
- **Licencia:** Creative Commons Attribution 3.0 Unported (CC BY 3.0). Atribución requerida (citar NCI/NIH y la publicación de Armato et al. 2011).
- **Cómo descargar:**
  - Vía **TCIA** usando `tcia_utils` (paquete Python oficial) o el NBIA Data Retriever. Los datos DICOM se sirven por API REST de TCIA.
  - Las anotaciones vienen en XML; **usa `pylidc`** (librería Python) para parsearlas en lugar de escribir tu propio parser XML — TCIA lo recomienda explícitamente.
  - Existe también una representación DICOM estandarizada de las anotaciones (DICOM-LIDC-IDRI-Nodules) en TCIA.
- **Gotchas para el EDA:**
  - Los 4 radiólogos anotan independientemente: define la regla de consenso (LUNA usa ≥3/4). Cuantifica la concordancia entre lectores.
  - 17 modelos de escáner distintos, slice thickness de 0.6 a 5.0 mm → alta variabilidad intra-dataset.

## 2. LUNA16 (LUng Nodule Analysis 2016)

- **Qué es:** subconjunto curado de LIDC-IDRI (888 scans, excluye slice thickness >2.5mm) con un **framework de evaluación FROC estandarizado**. Reference standard: nódulos ≥3mm aceptados por ≥3 de 4 radiólogos. ~1,186 nódulos positivos.
- **Fuente:** Grand Challenge: `https://luna16.grand-challenge.org/` (registro requerido). Data page: `https://luna16.grand-challenge.org/Data/`. También espejos en IEEE DataPort y Zenodo.
- **Formato:** MHD/RAW (SimpleITK lee esto directo). Dividido en 10 subsets (subset0–subset9) para cross-validation. Incluye `annotations.csv`, `candidates.csv`, y máscaras de pulmón.
- **Licencia:** CC BY 4.0 (los datos LUNA16); el LIDC subyacente es CC BY 3.0.
- **Cómo descargar:** registro en Grand Challenge → descarga de subsets. Alternativa: NVIDIA provee vía el MONAI bundle `monai_lung_nodule_ct_detection` una copia resampleada en NIfTI + los MHD/RAW originales — **usar esto ahorra el paso de resampling** y da un baseline de detección listo (mAP reportado ~0.85).
- **Gotchas:** usa el `evaluation script` oficial de LUNA16 para FROC y respeta `annotations_excluded.csv` (irrelevant findings) para no penalizar detecciones ambiguas.

## 3. LUNA25

- **Qué es:** reto 2025, training/development set derivado del **NLST**, con datos de imagen para detección de nódulos. Versión moderna del benchmark LUNA.
- **Fuente:** Zenodo — DOI `10.5281/zenodo.14223624` (usar `zenodo_get` para descargar por DOI). Reto: buscar "LUNA25 challenge" en Grand Challenge.
- **Formato:** NIfTI (según la publicación del reto).
- **Licencia:** verificar en la página de Zenodo/Grand Challenge al descargar (derivado de NLST, típicamente uso investigativo con atribución).
- **Rol:** detección moderna + set de validación adicional. Útil para comparar con LUNA16 y medir consistencia.

## 4. IQ-OTH/NCCD (Iraq-Oncology Teaching Hospital / National Center for Cancer Diseases)

- **Qué es:** ~1,190 slices de CT de 110 casos, en 3 clases: **normal (55 casos), benigno (15), maligno (40)**. Recolectado con escáner Siemens SOMATOM, 120 kV, slice 1mm. El dataset de clasificación más accesible.
- **Fuente:**
  - **Kaggle:** `https://www.kaggle.com/datasets/hamdallak/the-iqothnccd-lung-cancer-dataset` (imágenes ya exportadas, fácil vía Kaggle API).
  - **Mendeley Data (original DICOM):** `https://data.mendeley.com/datasets/bhmdr45bh2/1`
- **Licencia:** Mendeley Data bajo CC BY 4.0 (verificar); Kaggle según la página del dataset.
- **Cómo descargar:** Kaggle API (`kaggle datasets download -d hamdallak/the-iqothnccd-lung-cancer-dataset`) para la versión rápida en imágenes; Mendeley para el DICOM original si quieres el pipeline médico completo.
- **Gotchas para el EDA:**
  - **Fuerte desbalance de clases** (benigno muy subrepresentado: ~120 imágenes vs ~561 malignas). Documentar y planear estrategia (augmentation, class weights) — pero nunca augmentar antes de hacer el split.
  - Es a nivel de **slice 2D**, no volumen 3D → distinto pipeline que LIDC/LUNA. El manifiesto debe marcar `modality`/`source_format` para tratarlo aparte.
  - Población iraquí → parte del argumento de domain shift.

## 5. NLST (National Lung Screening Trial) — opcional, pesado

- **Qué es:** ~26,722 participantes de screening con LDCT, con **seguimiento y desenlace real de cáncer** (~1,060 casos de cáncer). No tiene anotaciones de lesión (solo outcome), por eso Sybil anotó los nódulos de los casos de cáncer por su cuenta.
- **Fuente:** National Cancer Institute Cancer Data Access System (CDAS): `https://cdas.cancer.gov/nlst/`. Requiere **solicitud de acceso aprobada** (no es descarga directa).
- **Licencia/acceso:** data use agreement con NCI. No redistribuible.
- **Rol:** validación con desenlace real (el "ground truth" más fuerte) y agregación a nivel paciente. **Dejar para después** — no bloquear la Fase 0 esperando la aprobación de acceso.

---

## Esquema de etiquetas unificado (para el manifiesto)

Mapear todo a un vocabulario común, documentado:

| Fuente | Etiqueta original | → `label` unificado | `label_type` |
|---|---|---|---|
| LIDC-IDRI | malignidad 1–2 | benign | nodule_malignancy |
| LIDC-IDRI | malignidad 3 | indeterminate | nodule_malignancy |
| LIDC-IDRI | malignidad 4–5 | malignant | nodule_malignancy |
| LUNA16 | nódulo en reference standard | nodule_positive | detection |
| LUNA16 | candidate no-nódulo | nodule_negative | detection |
| LUNA25 | anotación de nódulo | nodule_positive | detection |
| IQ-OTH/NCCD | normal | normal | slice_class |
| IQ-OTH/NCCD | benign | benign | slice_class |
| IQ-OTH/NCCD | malignant | malignant | slice_class |
| NLST | outcome cáncer (seguimiento) | cancer_outcome | patient_outcome |

Regla: el `master_manifest.parquet` guarda tanto la etiqueta original como la unificada, más la procedencia, para no perder información ni contar duplicados.

## Checklist de licencias (registrar en cada `SOURCE.md`)
- URL de descarga y fecha.
- Licencia exacta y si requiere atribución/cita.
- Si es redistribuible (LIDC/LUNA sí con atribución; NLST no).
- Cita bibliográfica requerida.

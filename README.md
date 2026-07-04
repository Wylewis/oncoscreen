# OncoScreen

Detección asistida (CADe/CADx) de cáncer pulmonar por imagen. Fase actual y contexto: ver [CLAUDE.md](CLAUDE.md) y [docs/STATE.md](docs/STATE.md).

## Desarrollo

```
make setup     # crea .venv e instala el paquete + dependencias de desarrollo
make test      # corre pytest
make lint      # ruff + black --check + mypy
make download DATASET=<nombre>   # descarga un dataset (ver DATASETS.md)
make eda       # regenera reports/eda/
make train     # entrena el baseline
```

Requiere Python 3.11+. `dcm2niix` es un binario compilado (no es paquete pip); instalar vía conda-forge o el gestor de paquetes del sistema si se necesita conversión DICOM→NIfTI fuera de las librerías Python del proyecto.

## Continuar en una laptop nueva (checklist de migración)

El repo es privado en GitHub (`Wylewis/oncoscreen`). Al llegar a la máquina nueva, primero leer en orden **[CLAUDE.md](CLAUDE.md) → [docs/STATE.md](docs/STATE.md) → [docs/DECISIONS.md](docs/DECISIONS.md)** para retomar exactamente donde quedó el proyecto (esto aplica igual si Claude Code corre con modelo en la nube o con un modelo local — el sistema de memoria no depende de eso). Luego clonar: `git clone https://github.com/Wylewis/oncoscreen.git` (pide autenticación por ser privado — usar un token o SSH).

Como el plan es perder internet en algún punto (vuelo) y seguir con un modelo local, todo lo que **requiere red** hay que resolverlo antes de embarcar; el resto es código puro y no depende de conexión.

### A. Con internet — hacer esto antes de perder conexión

- [ ] Clonar el repo y verificar espacio en disco (`df -h`). El stack completo (torch, monai, SimpleITK, lungmask, pylidc...) más los datasets pesan bastante — la máquina usada para el scaffolding solo tenía ~6GB libres y por eso `make setup` completo **todavía no se ejecutó** (ver bloqueador en docs/STATE.md). Confirmar que la laptop nueva tiene espacio antes de empezar.
- [ ] `make setup` completo — instala el paquete y todas las dependencias declaradas en `pyproject.toml`, necesita internet para descargar los paquetes (algunos, como torch, son grandes).
- [ ] `pre-commit run --all-files` una vez — la primera ejecución descarga los entornos de los hooks (ruff/black/mypy) desde GitHub; después quedan cacheados y funcionan offline.
- [ ] Credenciales/cuentas que pueden tardar en aprobarse — gestionarlas cuanto antes, incluso antes de tener la laptop si es posible:
  - Kaggle API token (`kaggle.json`) para IQ-OTH/NCCD.
  - Cuenta TCIA/NBIA para LIDC-IDRI.
  - Registro en Grand Challenge para LUNA16 (la aprobación puede tardar).
  - Zenodo (LUNA25, DOI `10.5281/zenodo.14223624`) — normalmente no requiere cuenta.
- [ ] Descargar datasets con `make download DATASET=<nombre>`, en el orden de DATASETS.md/PROJECT_PLAN.md: empezar por **IQ-OTH/NCCD** (liviano, rápido), seguir con **LIDC-IDRI + LUNA16** tanto como el tiempo/disco alcancen antes de abordar. NLST se deja para después (requiere aprobación de acceso, no bloquea nada).
- [ ] Precargar pesos que se descargan en tiempo de ejecución, no en `make setup` — fáciles de olvidar:
  - `lungmask` baja el U-Net preentrenado de segmentación pulmonar la primera vez que se invoca.
  - El bundle de MONAI (`monai_lung_nodule_ct_detection`) para el baseline CADe también se descarga al primer uso.
  Ejecutar cada uno una vez (con un ejemplo mínimo basta) mientras haya conexión para que queden en caché local.
- [ ] `git push` de cualquier cambio pendiente antes de perder conexión.

### B. Sin internet — desarrollo con modelo local (durante el vuelo)

Con los datasets ya descargados y el entorno ya instalado, todo esto es trabajo de código sobre lo que ya está en disco y no necesita red:

- Fase 0.3 — Ingesta y esquema unificado (`master_manifest.parquet`)
- Fase 0.4 — EDA por dataset y comparativo
- Fase 0.5 — Preprocesamiento (resample, HU windowing, lungmask, patches)
- Fase 0.6 — Splits por paciente
- Fase 0.7 — Baseline CADx / CADe (MLflow local es file-based, no necesita red)
- Fase 0.8 — Demo mínima

`git commit` no necesita internet (solo `git push`/`git pull` sí) — seguir commiteando normalmente. Actualizar **docs/STATE.md** y **docs/DECISIONS.md** al final de cada sesión como de costumbre; se suben todos los commits acumulados al reconectar.

### C. Al recuperar internet (al llegar al destino)

- `git push` de todo lo acumulado durante el vuelo.
- Descargar ahí cualquier dataset/paquete que faltó cachear antes de volar (p. ej. LIDC/LUNA16 completos si no alcanzó el tiempo).

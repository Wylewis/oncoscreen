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

# OncoScreen — Contexto de Negocio

> Para que Claude Code entienda **por qué** existe este proyecto y tome decisiones de ingeniería alineadas con el objetivo comercial. Léelo antes de escribir código: informa por qué priorizamos ciertas cosas (reproducibilidad, fine-tuning por sitio, sensibilidad sobre especificidad).

## 1. El problema

En Latinoamérica, la mayoría de las muertes por cáncer de pulmón no se deben a falta de tratamiento sino a **diagnóstico tardío**. El cáncer se detecta en fases avanzadas por: baja sospecha clínica en el primer nivel de atención, circuitos de derivación saturados, y falta de herramientas de detección temprana accesibles. El cáncer de pulmón es la principal causa de muerte oncológica de la región. La supervivencia a 5 años pasa de ~57% en estadio temprano a ~3% en estadio avanzado: **el tiempo de detección lo es todo.**

## 2. La solución

**OncoScreen**: software de detección asistida por IA (CADe/CADx) sobre imágenes médicas. Una clínica sube una TC de tórax (o radiografía), y el sistema marca regiones sospechosas de nódulos malignos y devuelve un puntaje de riesgo. **No diagnostica** — asiste al radiólogo a detectar antes y priorizar. El médico siempre confirma.

Frase que define el producto: "ver lo que el médico no alcanza a ver a tiempo, para adelantarse al diagnóstico".

## 3. Modelo de negocio

SaaS B2B para clínicas de nivel medio-alto. La propuesta de valor a la clínica: detección más temprana → mejores desenlaces, menos derivaciones tardías, uso más eficiente de exámenes caros (menos biopsias innecesarias sobre nódulos benignos).

**El "trato de datos" es central:** a la primera clínica de cada mercado se le ofrece instalación con el modelo base a cambio de que sus casos entrenen una versión calibrada a su población. La clínica gana un modelo mejor para sus pacientes; nosotros ganamos el dataset regional. Ese primer socio es el caso de referencia que abre las demás clínicas del país.

## 4. Estrategia de mercado: land-and-expand por país

1. **Bolivia primero** como campo de pruebas de bajo riesgo para validar el bucle completo (integración → inferencia → feedback del radiólogo → fine-tuning → mejora medible).
2. Luego **país por país** (Perú, Ecuador...), empezando por los de regulación sanitaria ágil, dejando los mercados grandes y regulatoriamente duros (Brasil/ANVISA, México/COFEPRIS) para cuando haya evidencia acumulada.
3. Cada país validado = caso de referencia para el siguiente + más datos para la red.

## 5. El foso competitivo (por qué esto es defendible)

Existen players globales fuertes (p.ej. Optellum, con FDA/CE y foundation model propio; Sybil, modelo académico open-source de MIT/Mass General Brigham). **No competimos con su algoritmo — los evitamos geográficamente.** Ellos priorizan NHS/US/EU, donde el reembolso justifica su costo regulatorio. LatAm es un mercado que no priorizan.

Nuestro diferenciador es triple y ninguno es "mejor modelo":
- **Población:** modelo calibrado a cohortes latinoamericanas reales (mestiza, andina, amazónica) que ellos no tienen. Los modelos globales se entrenaron en población mayoritariamente blanca/US.
- **Localización:** español, flujos de derivación reales de la región, precio acorde al mercado.
- **Presencia + datos:** estamos aquí y acumulamos un dataset regional multi-país que un global tardaría años en construir.

**Consecuencia técnica directa:** el valor no está en inventar el modelo, sino en la **arquitectura de fine-tuning por sitio + federated learning** que permite mejorar con los datos de cada clínica/país sin que esos datos crucen fronteras. Por eso el proyecto se diseña config-driven y con esquema de datos unificado desde el día uno: para que sumar un nuevo sitio sea trivial.

## 6. Estado actual y rol de esta fase

No tenemos datos de clínicas todavía. Esta fase (Fase 0) construye el **producto genérico demostrable** entrenado con datasets públicos, que es exactamente lo que necesitamos para llegar a la primera clínica y decir: "esto funciona, queremos afinarlo con sus casos para su población". El baseline no necesita ser SOTA; necesita funcionar end-to-end y ser creíble.

## 7. Cómo el negocio informa las decisiones de ingeniería

- **Sensibilidad > especificidad.** El error costoso es el falso negativo (decir "sano" a alguien con cáncer). Optimizamos y reportamos con eso en mente.
- **Reproducibilidad = auditoría.** Ser dispositivo médico regulado (AGEMED en Bolivia; a futuro FDA/CE) exige trazabilidad total de datos, experimentos y versiones de modelo. Se construye desde el inicio, no se agrega después.
- **Esquema unificado y config-driven = escalabilidad regional.** Cada dataset nuevo (o clínica nueva) debe integrarse sin reescribir el pipeline.
- **Domain shift es un ciudadano de primera clase.** Los datasets públicos son de otras poblaciones/escáneres. Medir y documentar ese shift no es académico: es la prueba de que el fine-tuning local aporta valor, que es el corazón de la venta.
- **Nada de "diagnóstico" en el producto.** Siempre "detección asistida / sospecha + score, el radiólogo decide". Es requisito regulatorio y de responsabilidad legal.

## 8. Roadmap más allá de esta fase (contexto, no para implementar ahora)
- Integración PACS/DICOM en clínica real.
- Fine-tuning con datos de la clínica ancla → delta de métrica medible.
- Multi-tenancy jerárquico (país → clínica).
- Federated learning (NVIDIA FLARE / Flower) multi-clínica, multi-país.
- Expansión a otros cánceres (mama/mamografía, piel/dermatoscopía) reusando el pipeline.

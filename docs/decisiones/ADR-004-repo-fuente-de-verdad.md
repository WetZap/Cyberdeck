# ADR-004 — Este repo con Claude Code como fuente de verdad

- **Estado**: aceptada (26 nov 2026)
- **Contexto**: el Proyecto de Claude anterior se había saturado: el estado vivía en conversaciones, no había un inventario real y el objetivo había ido derivando.
- **Decisión**: el estado del proyecto vive en este repo (inventario, roadmap, ADRs, bitácora, configs). Se trabaja con Claude Code desde el ThinkPad, que accede al deck por SSH.
- **Consecuencias**:
  - (+) Estado versionado; cada sesión empieza con contexto limpio a partir de `CLAUDE.md`.
  - (+) Las configs y los scripts permiten reproducir la instalación.
  - (+) Sirve de portfolio público.
  - (−) Exige disciplina: actualizar el inventario y la bitácora en cada sesión (`/cierre` ayuda).

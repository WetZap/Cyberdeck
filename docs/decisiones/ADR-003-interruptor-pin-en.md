# ADR-003 — Interruptor de panel por el pin EN del Geekworm

- **Estado**: sustituida por ADR-007 (2026-11-29), pendiente de la prueba de apagado. Se mantiene como referencia
- **Contexto**: hace falta encender y apagar desde un pulsador de panel.
- **Decisión**: llevar el pulsador al pin EN (enable) del Geekworm Pi5-5V5APD en lugar de cortar la línea de 5 V. Se desueldan los pads del interruptor deslizante integrado y se prolongan hasta el panel.
- **Motivo**: con el pin EN el pulsador no soporta la corriente de carga, se evita el pico de arranque y todas las salidas se cortan a la vez.
- **Datos que faltan antes de soldar**:
  - [ ] ¿El pulsador es enclavable o momentáneo? El anuncio ofrece las dos variantes y no consta cuál se compró. Si es momentáneo, necesita lógica de enclavamiento.
  - [ ] Tensión nominal del LED del pulsador: el anuncio ofrece 3-6 V o 12-24 V. Con 5 V solo funciona la de 3-6 V.
  - [x] Corriente nominal de los contactos: 4 A, con contactos 1NO1NC (anuncio del pulsador, CD-006). Sobra para el pin EN.
- **Hallazgo del 2026-11-28**: el power bank se apaga solo cuando el Geekworm corta la carga, y el pin EN no lo puede volver a encender. Hay que decidir en F2 cómo se enciende (botón del power bank accesible desde el panel, modo de baja corriente u otra alternativa). Ver `docs/hardware/alimentacion.md`.
- **Riesgo relacionado**: el perfil PD de 12 V es opcional y muchos power banks de 45 W no lo dan. Si el JUOVI no lo ofrece, la alternativa es un cable trigger PD de 20 V a jack DC → ADR nuevo.

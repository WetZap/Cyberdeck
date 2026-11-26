# ADR-003 — Interruptor de panel por el pin EN del Geekworm

- **Estado**: aceptada; falta el cableado definitivo (F2)
- **Contexto**: hace falta encender y apagar desde un pulsador de panel.
- **Decisión**: llevar el pulsador al pin EN (enable) del Geekworm Pi5-5V5APD en lugar de cortar la línea de 5 V. Se desueldan los pads del interruptor deslizante integrado y se prolongan hasta el panel.
- **Motivo**: con el pin EN el pulsador no soporta la corriente de carga, se evita el pico de arranque y todas las salidas se cortan a la vez.
- **Datos que faltan antes de soldar**:
  - [ ] ¿El pulsador es enclavable o momentáneo? Si es momentáneo, necesita lógica de enclavamiento.
  - [ ] Tensión nominal del LED del pulsador
  - [ ] Corriente nominal de los contactos
- **Riesgo relacionado**: el perfil PD de 12 V es opcional y muchos power banks de 45 W no lo dan. Si el JUOVI no lo ofrece, la alternativa es un cable trigger PD de 20 V a jack DC → ADR nuevo.

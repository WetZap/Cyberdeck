# ADR-002 — Kernel vendor 6.1.x en lugar de mainline

- **Estado**: aceptada (sep 2026)
- **Contexto**: con el kernel mainline la Orange Pi 5 Pro tenía fallos de arranque.
- **Decisión**: usar el kernel vendor de Rockchip (6.1.x) que trae BredOS.
- **Consecuencias**:
  - (+) Arranque fiable y soporte completo del SoC.
  - (−) Menos drivers recientes. **Antes de comprar el adaptador WiFi de F4 hay que confirmar que su driver compila o existe para 6.1 en aarch64.**

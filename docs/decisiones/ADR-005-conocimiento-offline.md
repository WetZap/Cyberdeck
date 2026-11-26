# ADR-005 — Conocimiento offline sin IA (estilo Project N.O.M.A.D.)

- **Estado**: propuesta; se decide en F6 tras una prueba previa
- **Contexto**: se quiere una biblioteca offline (Wikipedia, mapas, herramientas de datos y notas) sin IA. Project N.O.M.A.D. (Crosstalk Solutions, Apache-2.0) agrupa Kiwix, Kolibri, mapas ProtoMaps, CyberChef y FlatNotes, orquestados con Docker y servidos en el puerto 8080.
- **Problema**:
  - Oficialmente NOMAD se instala en sistemas basados en Debian (recomienda Ubuntu), y el deck lleva BredOS (Arch).
  - La documentación no garantiza soporte para ARM64.
  - Sin IA, NOMAD ocupa menos de 1 GB de RAM, así que con 4 GB va bien.
- **Opciones**:
  - **A. NOMAD en Docker sobre BredOS** usando su instalación avanzada con `docker compose`. Solo es viable si todas las imágenes son multi-arch (arm64).
  - **B. Los componentes en nativo**: `kiwix-serve` con ZIMs en el NVMe, CyberChef como web estática y mapas en PMTiles, detrás de un nginx o caddy con una portada propia. Más ligero y sin depender de Docker.
  - C. Contenedor o chroot de Debian solo para NOMAD. Es lo más pesado y solo tiene sentido si A falla y se quiere su panel a toda costa.
- **Prueba previa**: `docker manifest inspect` sobre cada imagen del `compose.yml` de NOMAD para comprobar si existe `linux/arm64`.
- **Decisión**: pendiente. Por defecto iría la B si la A no es viable.
- **Contenido inicial previsto**: Wikipedia en español (ZIM sin imágenes o con imágenes según el espacio), Wikibooks y manuales técnicos, mapa de España, CyberChef.

# Roadmap

**Fase activa: F0**

Cada fase tiene criterios de "hecho" que se pueden comprobar. Una fase solo se cierra cuando todos están marcados y la comprobación está anotada en la bitácora.

---

## F0 — Base del repo e inventario real

- [ ] Repo creado y subido a GitHub (público)
- [ ] Inventario físico: todas las filas de `inventario/inventario.csv` con `verificado=si` o eliminadas
- [ ] Revisar el Proyecto de Claude antiguo y pasar aquí cualquier avance posterior a septiembre de 2026
- [ ] `scripts/estado-deck.sh` ejecutado en el deck y la salida pegada en la bitácora
- [ ] Revisar y ajustar `docs/objetivo.md`

**Hecho cuando**: el inventario está verificado y el estado del deck está medido, no recordado.

## F1 — Sistema estable en NVMe

Último estado conocido (sep 2026): BredOS arranca desde la microSD y la migración de la raíz al NVMe está pendiente.

- [ ] Backup de la microSD que funciona (imagen con `dd` y SHA256)
- [ ] Migrar la raíz al NVMe, con la microSD solo como bootloader si hace falta
- [ ] `fstab` con `nofail` y timeouts, versionado en `config/`

**Hecho cuando**: `findmnt -no SOURCE /` devuelve `/dev/nvme…` y el deck arranca 5 veces seguidas sin emergency mode.

## F2 — Energía e interruptor

- [ ] Comprobar qué perfiles PDO da el power bank (¿ofrece 12 V?) → ADR si hay que cambiar el camino de entrada
- [ ] Concretar el pulsador: ¿enclavable o momentáneo?, tensión del LED y corriente de los contactos
- [ ] Cablear el interruptor al pin EN del Geekworm (ver ADR-003)
- [ ] Prueba de carga: `stress-ng` durante 30 min con NVMe y SDR conectados

**Hecho cuando**: enciende y apaga desde el panel, aguanta los 30 min de stress sin reinicios y la autonomía en reposo y en carga queda medida y anotada.

## F3 — SDR de punta a punta (CU3)

Último estado conocido: `rtl-sdr` instalado, módulo DVB en blacklist, `rtl_test` correcto y SDR++ a medio compilar.

- [ ] Terminar la compilación de SDR++ (`-DOPT_BUILD_AUDIO_SOURCE=OFF` y las fuentes que no se usan en OFF)
- [ ] Instalar `rtl_433` y `readsb` o `dump1090`
- [ ] Regla udev por grupo, versionada en `config/udev/`

**Hecho cuando**: hay audio FM demodulado, aviones decodificados y un dispositivo de 433 MHz decodificado.

## F4 — WiFi para pentest (CU1, CU2)

- [ ] Elegir y comprar un adaptador con modo monitor (MT7612U > RTL8812AU > AR9271; con soporte en el kernel 6.1 vendor) → ADR
- [ ] Instalar aircrack-ng, hcxdumptool/hcxtools, bettercap, nmap y wireshark-cli

**Hecho cuando**: `aireplay-ng --test` sale bien y el handshake de mi propia red queda capturado.

## F5 — Toolkit de ciber y RFID/NFC (CU4)

- [ ] Lista de herramientas de BlackArch que se instalan (selectiva, no el grupo entero) → `docs/toolkit.md`
- [ ] PN532 por USB-UART con libnfc y mfoc/mfcuk
- [ ] Decidir el uso de los módulos sobrantes (NRF24L01, receptores de 433, analizador lógico): integrarlos o descartarlos

**Hecho cuando**: la MIFARE propia queda leída y volcada y el toolkit está documentado.

## F6 — Conocimiento offline sin IA (CU5)

Project N.O.M.A.D. está pensado para Debian/Ubuntu y gestiona sus servicios con Docker. En BredOS (Arch) y aarch64 su soporte no está garantizado.

- [ ] **Prueba previa**: ¿las imágenes Docker de NOMAD son multi-arch (arm64)? ¿Funciona su instalación avanzada con `docker compose` en BredOS? → ADR-005
- [ ] Plan B nativo con los mismos componentes: `kiwix-serve` + ZIMs en el NVMe, CyberChef estático, mapas offline (PMTiles) y notas
- [ ] Hotspot WiFi del deck para entrar desde el móvil

**Hecho cuando**: Wikipedia en español, los mapas y CyberChef se abren desde el móvil conectado al deck, sin internet.

## F7 — Integración física (CU6)

- [ ] Anclar el ventilador de forma definitiva y distribuir los componentes en la caja
- [ ] Fijar el NVMe contra vibraciones (fue la causa del incidente de arranque)
- [ ] Gestión de cables y pasamuros para las antenas

**Hecho cuando**: la temperatura bajo carga con la caja cerrada está medida y es aceptable, y no hay desconexiones del NVMe tras transportarlo.

## F8 — Pulido y portfolio

- [ ] README con fotos, diagrama de bloques y diagrama de alimentación
- [ ] Guía de reinstalación desde cero en `docs/`
- [ ] Release v1.0

---

## Ideas aparcadas (no tocar sin crear antes una fase)

- Dispositivo de mano tipo Flipper con un ESP32
- Pantalla OLED en el panel con el estado (IP, batería, temperatura)
- Otros usos de los ESP32 y del ESP32-S3 dentro del deck

# Roadmap

**Fase activa: F2** (F1 cerrada el 2026-11-29)

Cada fase tiene criterios de "hecho" que se pueden comprobar. Una fase solo se cierra cuando todos están marcados y la comprobación está anotada en la bitácora.

---

## F0 — Base del repo e inventario real

- [x] Repo creado y subido a GitHub (público; comprobado el 2026-11-28)
- [x] Inventario físico: todas las filas de `inventario/inventario.csv` con `verificado=si` o eliminadas (2026-11-28: lo que existe está verificado; el resto queda `por_comprar` para F5 o `descartado`)
- [x] Revisar el Proyecto de Claude antiguo y pasar aquí cualquier avance posterior a septiembre de 2026 → reconstruido desde el historial de bash del deck (bitácora del 2026-11-28; la última actividad es del 8 ago)
- [x] `scripts/estado-deck.sh` ejecutado en el deck y la salida pegada en la bitácora (`bitacora/estado-2026-11-28.txt`)
- [x] Revisar y ajustar `docs/objetivo.md` (2026-11-28: caja de plástico y CU7, desarrollo con ESP32)

**Hecho cuando**: el inventario está verificado y el estado del deck está medido, no recordado.

## F1 — Sistema estable en NVMe

Estado medido (2026-11-28): la raíz está en la microSD, el `fstab` está roto (`/home` duplicado y `/data` sin `nofail`) y el NVMe tiene `/data` montado. Decisión: reinstalar BredOS limpio con la raíz en el NVMe (ADR-006).

- [x] Backup: configs y lista de paquetes en `config/antes-de-reinstalar/`, home copiado al ThinkPad, imagen de la microSD con `dd` y SHA256 (2026-11-28, ver `docs/reinstalacion.md`)
- [x] Reinstalar BredOS (imagen con SHA256 comprobado) documentando cada paso en `docs/reinstalacion.md`
- [x] Migrar la raíz al NVMe, con la microSD solo como bootloader (no se ve SPI flash). Arranca el 2026-11-29
- [x] Subvolumen `@data` montado en `/data`
- [x] WiFi estable: se queda `iwd` (`wpa_supplicant` no autentica con el AP6256); la red PLUS queda sin autoconectar
- [x] Snapshot manual del sistema limpio y primera actualización completa (545 paquetes)
- [x] 5 arranques seguidos limpios (2026-11-29): raíz en el NVMe, `/data` montado, 0 servicios fallidos, sin emergency mode
- [x] `fstab` versionado en `config/etc/fstab`. No hace falta `nofail`: `/data` es un subvolumen del mismo btrfs que la raíz

**Hecho cuando**: `findmnt -no SOURCE /` devuelve `/dev/nvme…` y el deck arranca 5 veces seguidas sin emergency mode.

## F2 — Energía e interruptor

- [x] Comprobar qué perfiles PDO da el power bank: sí da 12 V 3 A (etiqueta, 2026-11-29)
- [x] ~~Pulsador en el pin EN~~ → sustituido por ADR-007: se enciende con el botón del power bank y se apaga con `poweroff`
- [x] Prueba de ADR-007 (2026-11-29): arranca con el botón del power bank; tras `poweroff` hay que pasar el Geekworm a OFF para que el power bank se corte
- [x] Prueba de carga: `stress-ng` durante 30 min con NVMe y SDR conectados (2026-11-29: sin reinicios, 0 muestras SDR perdidas, 91 °C máx. fuera de la caja)
- [x] Autonomía en uso típico: **5 h 25 min** (2026-11-29; SDR sin recibir casi toda la prueba, ver `docs/hardware/alimentacion.md`)
- [ ] Autonomía en reposo, con el power bank al 100 % (registro en `/data/medidas/registro.csv`) → `scripts/prueba-autonomia.sh reposo|uso` y `scripts/resumen-autonomia.py`

**Hecho cuando**: enciende con el botón del power bank, se apaga con `poweroff` + Geekworm en OFF sin gastar batería en reposo, aguanta los 30 min de stress sin reinicios y la autonomía en reposo y en carga queda medida y anotada.

## F3 — SDR de punta a punta (CU3)

- [x] Antes de instalar software: snapper + snap-pac sobre el `@.snapshots` existente y `.pacnew` revisados (2026-11-29)

Último estado conocido (ago 2026, antes de reinstalar): `rtl-sdr` instalado, módulo DVB en blacklist, `rtl_test` correcto y SDR++ compilado e instalado. Tras reinstalar hay que rehacerlo.

- [ ] SDR++: paquete `sdrpp` de BlackArch, o compilarlo con los flags de `docs/aprendizajes.md`
- [ ] Instalar `rtl_433` y `readsb` o `dump1090`
- [x] Regla udev por grupo `plugdev`, versionada en `config/etc/udev/rules.d/20-rtlsdr.rules` (2026-11-29, `scripts/preparar-medidas.sh`)

**Hecho cuando**: hay audio FM demodulado, aviones decodificados y un dispositivo de 433 MHz decodificado.

## F4 — WiFi para pentest (CU1, CU2)

- [ ] Probar los adaptadores en mano: TL-WN823N (RTL8192EU, `rtl8xxxu`) y Archer T3U Plus (RTL8812BU, `rtw88_8822bu`/`88x2bu`). Ambos drivers están en el kernel 6.1 vendor. Solo si ninguno inyecta, comprar un MT7612U → ADR
- [ ] Instalar aircrack-ng, hcxdumptool/hcxtools, bettercap, nmap y wireshark-cli

**Hecho cuando**: `aireplay-ng --test` sale bien y el handshake de mi propia red queda capturado.

## F5 — Toolkit de ciber, RFID/NFC y ESP32 (CU4, CU7)

- [ ] Lista de herramientas de BlackArch que se instalan (selectiva, no el grupo entero) → `docs/toolkit.md`
- [ ] PN532 por USB-UART con libnfc y mfoc/mfcuk
- [x] Decidir el uso de los módulos sobrantes (NRF24L01, receptores de 433, analizador lógico): descartados el 2026-11-28
- [ ] Comprar el PN532 (CD-015) y el lector de 125 kHz (CD-016), con producto concreto y precio
- [ ] Añadir al inventario los ESP32 y ESP32-S3 que hay
- [ ] Drivers USB-serie en el kernel (`cp210x`, `ch341`, `cdc_acm`) y el usuario en el grupo `uucp`
- [ ] Toolchain de ESP32 (PlatformIO o ESP-IDF/arduino-cli; elegir → ADR) con los paquetes y librerías **precargados para usarla sin internet**

**Hecho cuando**: la MIFARE propia queda leída y volcada, el toolkit está documentado y un ESP32 se flashea desde el deck sin internet.

## F6 — Conocimiento offline sin IA (CU5)

Project N.O.M.A.D. está pensado para Debian/Ubuntu y gestiona sus servicios con Docker. En BredOS (Arch) y aarch64 su soporte no está garantizado.

- [ ] **Prueba previa**: ¿las imágenes Docker de NOMAD son multi-arch (arm64)? ¿Funciona su instalación avanzada con `docker compose` en BredOS? → ADR-005
- [ ] Plan B nativo con los mismos componentes: `kiwix-serve` + ZIMs en el NVMe, CyberChef estático, mapas offline (PMTiles) y notas
- [ ] Hotspot WiFi del deck para entrar desde el móvil

**Hecho cuando**: Wikipedia en español, los mapas y CyberChef se abren desde el móvil conectado al deck, sin internet.

## F7 — Integración física (CU6)

- [ ] Anclar el ventilador de forma definitiva y distribuir los componentes en la caja
- [ ] Ventilador controlado por temperatura: overlay que activa PWM1 para la toma `FAN` (ver `docs/hardware/refrigeracion.md`)
- [ ] Flujo de aire de la caja: entrada y salida, y repetir la prueba de carga con la caja cerrada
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
- Integrar un ESP32 o un ESP32-S3 *dentro* del deck como periférico (desarrollar para ellos ya es el CU7)

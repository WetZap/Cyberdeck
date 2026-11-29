# CLAUDE.md — Cyberdeck WetZap

Contexto para Claude Code. Léelo entero al empezar cada sesión.

## Qué es este proyecto

Cyberdeck casero y portátil dentro de una caja de herramientas de plástico, para:

1. **Pentest** (WiFi, red, RFID/NFC) sobre equipos y redes propios o autorizados.
2. **SDR** (recepción: FM, ADS-B, 433 MHz, análisis de espectro).
3. **Conocimiento offline sin IA** al estilo Project N.O.M.A.D.: Wikipedia, mapas, CyberChef y notas, servidos en local.
4. **Centro de desarrollo para ESP32**: compilar, flashear y depurar por serie, también sin internet (CU7). Los proyectos con ESP32 van en repos aparte.

Objetivo y alcance completos: `docs/objetivo.md`. **Si una tarea no encaja en ese documento, avisa antes de hacerla.**

Fuera de alcance: IA local, hacer de host del asistente Jarvis, servidor 24/7 y dispositivo de mano tipo Flipper.

## Hardware (resumen; la fuente de verdad es `inventario/inventario.csv`)

- Orange Pi 5 Pro, RK3588S, **4 GB RAM**
- NVMe de 2 TB (M.2 2280, PCIe 2.0 x1) y microSD para el arranque
- Power bank JUOVI 20000 mAh 45 W → Geekworm Pi5-5V5APD (PD → 5 V/5 A)
- Pantalla táctil de 7" a 1280×800 (HDMI + USB-C, con altavoces)
- RTL-SDR (RTL2832U)
- WiFi integrado AP6256: **no sirve para monitor ni inyección**, hace falta un adaptador USB

## Software

- BredOS (Arch Linux ARM, aarch64) con kernel vendor 6.1.x y overlay de BlackArch → ver `docs/decisiones/`
- Gestores: `pacman`, `yay`. Lo que falte en el mirror aarch64 de BlackArch se compila desde el código fuente.
- Host de trabajo: ThinkPad con EndeavourOS (zsh). Al deck se accede por `ssh deck`, que apunta a `cyberdeck.local` (mDNS, funciona en cualquier red). `ssh deck-ip` es el respaldo por IP. Las dos usan `HostKeyAlias cyberdeck` en `~/.ssh/config`.

## Cómo trabajamos (reglas)

1. **Fase a fase.** Trabaja solo en la fase activa de `ROADMAP.md`. Propón el siguiente paso y espera confirmación antes de avanzar.
2. **Pide confirmación explícita antes de cualquier paso irreversible**: `dd`, particionado, `mkfs`, flasheo, cambios en el bootloader o en `fstab`, borrado de datos, y cualquier paso que implique soldar o cortar.
3. **Comprueba el SHA256** de toda imagen antes de flashearla. Sin excepciones.
4. **Prioriza lo económico.** Si propones una compra, da un producto concreto (enlace o ID de AliExpress/Amazon), su precio aproximado y una alternativa más barata si existe.
5. **El inventario manda.** Si una pieza entra, sale, se instala o se descarta, actualiza `inventario/inventario.csv` en el mismo commit.
6. **Las decisiones van en un ADR.** Toda decisión no trivial (OS, alimentación, compras grandes) se escribe en `docs/decisiones/ADR-XXX-*.md` con su motivo.
7. **Bitácora al cerrar.** Al terminar la sesión, añade `bitacora/AAAA-MM-DD.md` con lo hecho, lo pendiente y los problemas (o usa `/cierre`).
8. **No inventes estado.** Si no sabes cómo está algo en el deck, compruébalo (`scripts/estado-deck.sh`) o pregunta.
9. **Legalidad**: en RF solo recepción salvo bandas ICM a potencia legal. Ataques WiFi y RFID solo contra equipos propios.

## Trampas conocidas (detalle en `docs/aprendizajes.md`)

- Ejecuta `sudo -v` antes de pipelines largos con sudo: el PAM con huella se queda bloqueado en silencio a mitad.
- La etiqueta `uaccess` de udev no aplica por SSH: los permisos del RTL-SDR necesitan regla de grupo.
- Usa el kernel vendor 6.1 y no el mainline, que daba fallos de arranque en el RK3588S.
- Las entradas del NVMe en `fstab` llevan `nofail,x-systemd.device-timeout=10s`. Si el conector pierde contacto, el sistema arranca en emergency mode.
- La cobertura del mirror aarch64 de BlackArch es incompleta: comprueba que un paquete existe antes de depender de él.

## Mapa del repo

| Ruta | Contenido |
|---|---|
| `ROADMAP.md` | Fases, fase activa y criterios de "hecho" |
| `docs/objetivo.md` | Casos de uso, alcance y lo que NO es el deck |
| `docs/decisiones/` | ADRs |
| `docs/hardware/` | Alimentación, cableado, pinouts y fotos |
| `docs/aprendizajes.md` | Problemas resueltos y trampas |
| `inventario/` | Inventario CSV y su esquema |
| `config/` | Configs del deck versionadas (fstab, udev, modprobe…) |
| `scripts/` | Scripts de diagnóstico y setup |
| `bitacora/` | Una entrada por sesión |
| `.claude/commands/` | `/inicio` y `/cierre` (abre Claude Code desde la carpeta del repo para que aparezcan) |

# ADR-006 — Reinstalar BredOS desde cero con la raíz en el NVMe

- **Estado**: aceptada (2026-11-28)
- **Contexto**: el deck arranca y funciona, pero el sistema actual es el resultado de pruebas sin documentar (28 jul – 8 ago 2026). Se ha evaluado si conviene dejarlo como está, reinstalar el mismo sistema o cambiar de SO. Diagnóstico en `bitacora/2026-11-28.md`.

## Opciones

### A. No hacer nada (arreglar en caliente)

- (−) `fstab` roto: `/home` aparece dos veces y systemd ignora sin avisar la entrada del NVMe. A `/data` le falta `nofail`.
- (−) La raíz está en la microSD y `/usr/share/seclists` es un symlink a `/data`.
- (−) Hay 433 actualizaciones pendientes, paquetes de pruebas fuera de alcance y ningún snapshot configurado, aunque el sistema usa btrfs.
- (−) No queda una guía de reinstalación.
- (+) Es lo más rápido.

### B. Cambiar a Armbian (Debian 13) con kernel mainline

- (+) Kernel mainline 6.18 en el catálogo de Armbian. Debian facilita Docker y NOMAD (ADR-005).
- (−) El soporte de Armbian para la Orange Pi 5 Pro es de nivel *community*. El device tree de la placa seguía en revisión upstream (v10, mayo de 2026). Hay informes de 2026 de U-Boot en SPI que no arranca desde el NVMe o que deja la placa inservible.
- (−) Cambia el ecosistema respecto al host (Arch/EndeavourOS). Metasploit y BlackArch no están en Debian.
- (−) Repite el intento que se abandonó en ADR-001.

### C. Reinstalar BredOS limpio con la raíz en el NVMe (elegida)

- (+) Todo lo que necesitan los casos de uso está en los repos del deck (comprobado el 2026-11-28): `rtl_433`, `dump1090`/`dump1090_rs`, `sdrpp` (BlackArch), `kiwix-tools`, `libnfc`, `mfoc`, `aircrack-ng`, `hcxdumptool` y `bettercap`.
- (+) Kernel vendor 6.1 (ADR-002), GPU con panfork y pantalla funcionando.
- (+) Se reutiliza lo aprendido y cada paso se documenta, así que la reinstalación sirve como guía para F8.
- (−) El kernel vendor 6.1 se queda atrás respecto a mainline. Los drivers de los adaptadores WiFi candidatos sí vienen incluidos (ver consecuencias).

## Decisión

Opción C: BredOS limpio, raíz en el NVMe y microSD solo para el arranque. Antes de borrar nada se hace backup completo.

## Consecuencias

- El sistema no ve ninguna SPI flash (`/proc/mtd` vacío), así que se mantiene la microSD para el bootloader y `/boot`, con `root=` apuntando al NVMe. El procedimiento se concreta en F1.
- La seguridad mecánica del NVMe pasa a ser crítica: si pierde contacto, `nofail` no salva la raíz. Hay que fijarlo antes de cerrar la caja (F7).
- Instalación selectiva: solo las herramientas de los casos de uso CU1 a CU6, nada de grupos enteros de BlackArch.
- Activar snapshots de btrfs (snapper o similar) antes de la primera actualización grande, por tratarse de una distro rolling.
- WiFi (F4): el kernel `6.1.75-rkr3` ya trae `mt76x2u` (MT7612U), `mt7921u`, `rtw88_8822bu` y `88x2bu` (RTL8812BU, Archer T3U Plus), `rtl8xxxu` (RTL8192EU, TL-WN823N) y `88XXau` (RTL8812AU). **No trae `ath9k_htc`** (AR9271). Que un driver esté no garantiza que la inyección funcione: hay que probarla en F4.
- Se revisa B si, más adelante, la Orange Pi 5 Pro pasa a soporte *standard* en Armbian o su device tree entra en mainline.

# Reinstalación desde cero

Guía para reinstalar el deck desde cero (ADR-006). Empieza como plan de F1 y se completa con los comandos reales a medida que se ejecutan. Lo marcado con ⚠️ es irreversible y requiere confirmación explícita.

## Esquema objetivo

```text
microSD (SanDisk Extreme Go 64 GB)   NVMe (2 TB)
└─ solo el bootloader (U-Boot)  ──▶  ├─ p1 /boot (vfat, de la imagen)
                                     └─ p2 /     (btrfs, ampliada a todo el disco)
                                          ├─ @ / @home / @log / @pkg / @.snapshots
                                          └─ @data → /data
```

- La placa no expone SPI flash (`/proc/mtd` vacío), así que la microSD lleva el bootloader. El RK3588 lo lee del sector 64 de la tarjeta.
- Un único btrfs para todo el disco, sin particiones de tamaño fijo. Los datos van en el subvolumen `@data`.

## Imagen

| Campo | Valor |
| --- | --- |
| Fichero | `BredOS-ARM-OPI5-PRO-2026-01-22.img.xz` (1,75 GB) |
| Origen | <https://github.com/BredOS/images/releases/tag/2026-01-22> |
| SHA256 (digest de GitHub) | `b3d1e2cc8faa20190a414ec2c293d5a19d0020f7576f8a44a39b129a76830725`, comprobado en el ThinkPad el 2026-11-28 ✅ |
| Kernel | vendor (no hay variante mainline para la Pro) |
| Copia local | `~/Documentos/Claude/Cyberdeck/imagenes/` (fuera del repo) |

## Plan

### 0. Backup (hecho el 2026-11-28)

- Configs y lista de paquetes en `config/antes-de-reinstalar/`.
- Home en `~/Documentos/Claude/Cyberdeck/backup-deck-2026-11-28/`.
- Imagen completa de la microSD en la misma carpeta: `microsd-2026-11-28.img` (63 864 569 856 bytes, el tamaño exacto de la tarjeta), comprimida como `.img.zst`.
  - SHA256: `b211676f89b3c2f34c0c2f2043dc041b3706943cf3bbabdf1f018d9035942b91`. Coincide entre lo leído de la tarjeta y lo escrito en disco.
  - Leída con un lector USB 2.0 a unos 20 MB/s (unos 50 min).
  - Restaurar: `zstd -dc microsd-2026-11-28.img.zst | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync` ⚠️ (comprueba antes `/dev/sdX` con `lsblk`).

### 1. Escribir la imagen en el NVMe ⚠️

El NVMe no se puede conectar al ThinkPad, así que se usa el sistema antiguo de la microSD como instalador:

1. Arrancar el deck con la microSD antigua, **alimentado con el cargador de pared**. El power bank se apaga solo por bajo consumo, y cortar la corriente a mitad de `dd` deja el NVMe a medias.
2. Copiar la imagen al home del deck, que está en la microSD con 53 G libres. No a `/tmp`, que va en RAM, ni a `/data`, que se va a borrar: `scp imagenes/BredOS-…img.xz deck:`
3. Comprobar el SHA256 **en el deck**.
4. Comentar en el `fstab` de la microSD las entradas `/data` y `/home` (ext4) del NVMe. Si no, al arrancar otra vez el sistema antiguo no las encontraría y entraría en emergency mode.
5. `sudo umount /data`
6. ⚠️ `xzcat … | sudo dd of=/dev/nvme0n1 bs=4M status=progress conv=fsync`. Borra `/data` y la partición de 250 G.
7. Comprobar con `lsblk -f` que el NVMe tiene las particiones de la imagen y que su UUID **no coincide** con el de la microSD (`ee5e96cb-…`).

### 2. Dejar la microSD solo con el bootloader ⚠️

- Por concretar: copiar los primeros 16 MiB de la imagen nueva a la microSD (idbloader + U-Boot) y borrar las firmas de sus particiones antiguas. Así U-Boot no encuentra sistema en la SD y pasa al NVMe.
- **Comprobado el 2026-11-28** con `strings` sobre la imagen: lleva un U-Boot vendor 2017.09 (compilado el 9 dic 2024) con `boot_targets=mmc0 mmc1 nvme scsi …` y `bootcmd_nvme` definido. Si las MMC no tienen sistema arrancable, pasa al NVMe. Falta confirmarlo arrancando de verdad.
- La imagen descomprimida ocupa unos 5,1 GiB.

### 3. Primer arranque desde el NVMe

- Comprobar con `findmnt -no SOURCE /` → `/dev/nvme0n1p2`.
- Ampliar la partición 2 y el btrfs a todo el disco, si la imagen no lo hace sola.
- Crear el subvolumen `@data` y montarlo en `/data` (con `nofail`).
- `fstab` revisado con `findmnt --verify` y versionado en `config/etc/fstab`.
- 5 arranques seguidos sin emergency mode (criterio de F1).

### 4. Configuración base (F1 → F3)

- Usuario, hostname `cyberdeck`, `es_ES.UTF-8`, teclado `es`, `Europe/Madrid` (ver `config/antes-de-reinstalar/sistema.txt`).
- sshd y la clave del ThinkPad.
- Snapshots de btrfs antes de la primera actualización grande.
- Paquetes: **solo** los de los casos de uso, a partir de `config/antes-de-reinstalar/paquetes-explicitos.txt` filtrado.

## Recuperación

Si el deck no arranca tras los pasos 1 o 2: restaurar la microSD desde `microsd-2026-11-28.img` en el ThinkPad. Si ni eso funciona, usar el cable MaskROM (CD-011).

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

### 1 bis. Resultado del paso 1 (2026-11-28)

- `dd` correcto. `partprobe` avisa de que la GPT no usa todo el disco: es normal, porque la imagen es de unos 5 GB. Se arregla al ampliar (paso 3).
- ⚠️ **Las imágenes de BredOS usan UUID fijos**: el NVMe quedó con los mismos UUID y PARTUUID que la microSD antigua (`773D-0F6F` y `ee5e96cb-…`). El kernel rechaza el btrfs duplicado (`BTRFS warning: duplicate device`), pero `/dev/disk/by-uuid` pasa a apuntar al NVMe. **No reinicies con los dos sistemas presentes**: el arranque elegiría al azar.
- Particiones de la imagen: p1 empieza en el sector 30720 (15 MiB) y p2 en el 1032192.

### 2. Dejar la microSD solo con el bootloader ⚠️ (hecho el 2026-11-28)

En el ThinkPad, con la microSD como `/dev/sda` (comprobado por tamaño y UUID, y desmontada):

```bash
# Extraer el bootloader de la imagen (sectores 0-30719; el idbloader con firma RKNS empieza en el sector 64)
xz -dc BredOS-ARM-OPI5-PRO-2026-01-22.img.xz | head -c $((30720*512)) > bootloader-OPI5-PRO-2026-01-22.bin
sudo wipefs -a /dev/sda1 /dev/sda2   # firmas vfat y btrfs
sudo wipefs -a /dev/sda              # GPT principal, GPT de respaldo y PMBR
sudo dd if=bootloader-OPI5-PRO-2026-01-22.bin of=/dev/sda bs=512 skip=64 seek=64 conv=fsync
sudo dd if=/dev/sda bs=512 skip=64 count=30656 status=none | sha256sum
# → d4fb6c99091308d2aaab32c07f800196e2b715415dadfbc318404583643ffd78 (igual que el .bin)
```


- **Comprobado el 2026-11-28** con `strings` sobre la imagen: lleva un U-Boot vendor 2017.09 (compilado el 9 dic 2024) con `boot_targets=mmc0 mmc1 nvme scsi …` y `bootcmd_nvme` definido. Si las MMC no tienen sistema arrancable, pasa al NVMe. Falta confirmarlo arrancando de verdad.
- La imagen descomprimida ocupa unos 5,1 GiB.

### 3. Primer arranque desde el NVMe

**Resultado (2026-11-28/29)**:

- Arranca la sesión en vivo de BredOS con el usuario `bred` y el instalador **Bakery** en el escritorio. El instalador no pregunta por disco: configura en el sitio el sistema que ya está en el NVMe.
- Bakery se queda en el **90 % ("Finalizing installation")** sin avanzar. En realidad ha terminado: usuario, hostname y servicios aplicados. Las líneas `EXCEPTION: Created symlink…` son la salida normal de `systemctl enable`. Lo único que falla es `cups.socket`, que no existe en la imagen. La ventana espera un aviso que nunca llega.
- Cómo comprobarlo sin root: `id <usuario>`, `cat /etc/hostname` y `systemctl is-enabled bluetooth fstrim.timer oemcleanup.service`. Si `sudo` pide contraseña a `bred`, `final_setup` ya ha borrado la regla temporal de `sudo` sin contraseña.
- ⚠️ **Antes de reiniciar**, comprueba que puedes entrar con el usuario nuevo (`ssh-copy-id usuario@IP`). En el siguiente arranque, `oemcleanup` borra `bred`.
- Quitar `autologin-user=bred` de `/etc/lightdm/lightdm.conf` antes de reiniciar.
- Tras reiniciar: `/` está en `/dev/nvme0n1p2`, `bred` ya no existe, no hay unidades fallidas y **la partición se amplía sola a todo el disco** (1,8 TiB) en el primer arranque.
- El teclado de la sesión en vivo está en inglés: `setxkbmap es` antes de escribir símbolos.

**Pendiente de este paso**:

- [x] Comprobar con `findmnt -no SOURCE /` → `/dev/nvme0n1p2`.
- [x] Ampliar la partición 2 y el btrfs a todo el disco: lo hizo sola la imagen.
- [x] Crear el subvolumen `@data` y montarlo en `/data`. No lleva `nofail`: está en el mismo btrfs que la raíz, así que si falta el NVMe falta todo.
  ```bash
  sudo mount -o subvolid=5 /dev/nvme0n1p2 /mnt/btrfs-top
  sudo btrfs subvolume create /mnt/btrfs-top/@data
  sudo umount /mnt/btrfs-top
  # fstab: UUID=… /data btrfs rw,relatime,ssd,discard=async,compress=zstd,space_cache=v2,subvol=/@data 0 0
  ```
- [x] Snapshots de solo lectura del sistema recién instalado, antes de actualizar: `@-limpio-2026-11-29` y `@home-limpio-2026-11-29` en la raíz del btrfs (subvolid 5), fuera de `/.snapshots`.
- `fstab` revisado con `findmnt --verify` y versionado en `config/etc/fstab`.
- 5 arranques seguidos sin emergency mode (criterio de F1).

### 4. Configuración base (F1 → F3)

- Usuario, hostname `cyberdeck`, `es_ES.UTF-8`, teclado `es`, `Europe/Madrid` (ver `config/antes-de-reinstalar/sistema.txt`).
- sshd y la clave del ThinkPad.
- [x] Snapshots automáticos con snapper + snap-pac (2026-11-29). Como `@.snapshots` ya existe y está montado, se sigue el método de la wiki de Arch:
  ```bash
  sudo pacman -S --needed snapper snap-pac
  sudo umount /.snapshots && sudo rmdir /.snapshots
  sudo snapper -c root create-config /
  sudo btrfs subvolume delete /.snapshots     # el que crea snapper dentro de @
  sudo mkdir /.snapshots && sudo mount /.snapshots && sudo chmod 750 /.snapshots
  # /etc/snapper/configs/root: TIMELINE_CREATE="no", NUMBER_LIMIT="10", NUMBER_LIMIT_IMPORTANT="5"
  sudo systemctl enable --now snapper-cleanup.timer
  ```
  Configuración versionada en `config/etc/snapper/configs/root`. Snapshot #1 = "base".
  - **Para volver atrás**: el arranque fija `rootflags=subvol=@`, así que `snapper rollback` **no** sirve. Para deshacer los cambios de una operación de pacman: `sudo snapper -c root undochange PRE..POST`. Para restaurar entero: desde la raíz del btrfs (subvolid 5), renombrar `@` y crear un `@` nuevo con `btrfs subvolume snapshot` del snapshot deseado.
- [x] Primera actualización (2026-11-29): 545 paquetes. El kernel no cambia (`6.1.75-rkr3`). Hace falta `--ask=4` para aceptar que `geocode-glib` sustituya a `geocode-glib-common`. Lanzada con `systemd-run` para que siga aunque se caiga el SSH:
  ```bash
  sudo systemd-run --unit=actualizacion --property=StandardOutput=file:/root/actualizacion.log \
    bash -c "pacman -Sy --noconfirm --needed archlinux-keyring bredos-keyring && pacman -Su --noconfirm --ask=4"
  ```
- [x] `.pacnew` revisados (2026-11-29): se conservan los ficheros de BredOS (`pacman.conf` con sus repos, `environment` con `PAN_MESA_DEBUG`, `lightdm.conf`, `avahi`, `makepkg.conf`, `locale.gen`) y se borran los `.pacnew`. Solo se aceptan los dos perfiles de `tpm2-tss`. **No sustituir nunca `passwd`, `group`, `shadow` ni `gshadow`**: borrarían los usuarios.
- WiFi: se queda `iwd`. Con `wpa_supplicant` el AP6256 se asocia, pero la autenticación caduca (ver `docs/aprendizajes.md`). La red `DIGIFIBRA-PLUS-UAHk` queda con `autoconnect=no` y `DIGIFIBRA-UAHk` con prioridad 10.
- Paquetes: **solo** los de los casos de uso, a partir de `config/antes-de-reinstalar/paquetes-explicitos.txt` filtrado.

## Recuperación

Si el deck no arranca tras los pasos 1 o 2: restaurar la microSD desde `microsd-2026-11-28.img.zst` en el ThinkPad. **Antes, borra el NVMe o cambia sus UUID**: si no, el sistema antiguo y el nuevo comparten UUID y el arranque es impredecible. Si ni eso funciona, usar el cable MaskROM (CD-011).

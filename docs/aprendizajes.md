# Aprendizajes y trampas

Problemas que ya costaron tiempo. Antes de tocar el arranque, el flasheo o los paquetes, revisa esta lista.

## Flasheo y arranque

- **SHA256 siempre antes de flashear.** Varios arranques fallidos venían de una verificación saltada o fallida.
- **Primer arranque con el NVMe desconectado**, para que U-Boot no se confunda al arrancar desde la microSD.
- **Kernel vendor 6.1** y no mainline (ADR-002).
- **microSD A2** para usarla como raíz: SanDisk Extreme de 64 GB (A2) mejor que la serie Endurance (sin A2) o la Extreme de 32 GB (solo A1).
- Herramientas: `dd` en Linux; balenaEtcher en Windows, que acepta `.xz` y verifica solo. `f3probe` para comprobar la capacidad real del NVMe y H2testw para detectar microSD falsificadas.

## Incidente: emergency mode al cerrar la caja

- **Síntoma**: al meter la placa en la caja, systemd entraba en emergency mode porque no encontraba la partición del NVMe por UUID.
- **Causa probable**: tornillo de retención del M.2 flojo o conector PCIe que perdía contacto por la flexión de la placa.
- **Arreglo**: añadir `nofail,x-systemd.device-timeout=10s` a la entrada `/data` de `fstab` y poner el campo de fsck a `0`.
- **Pendiente**: el arreglo de fondo es mecánico (F7). `nofail` no sirve cuando la raíz está en el NVMe (F1), así que antes de migrar hay que asegurar la fijación del NVMe.

## Paquetes y herramientas

- Mirror aarch64 de BlackArch incompleto: comprueba con `pacman -Sl blackarch | wc -l` y `pacman -Si <paquete>`, y compila si no está.
- SDR++ desde el mirror de BlackArch fallaba (mirror `ftp.halifax.rwth-aachen.de` con timeout en aarch64), así que se compila desde GitHub.
- Al compilar SDR++, `libairspy` falta: se resuelve desactivando las fuentes que no se usan con `-DOPT_BUILD_*_SOURCE=OFF`. `rtaudio` se instala con `sudo pacman -S rtaudio`. Pendiente añadir `-DOPT_BUILD_AUDIO_SOURCE=OFF`.
- Pega `make` y `make install` como **comandos separados**: un error de pegado los juntó en uno malformado.
- `uaccess` de udev no aplica por SSH: para el RTL-SDR hace falta una regla de grupo (`plugdev` o similar).
- `sudo -v` antes de pipelines largos: el PAM con huella bloquea en silencio a mitad.

## WiFi

- El AP6256 integrado (Broadcom) **no hace modo monitor ni inyección**, aunque `iw` liste "monitor". Hace falta un adaptador USB.

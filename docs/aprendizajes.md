# Aprendizajes y trampas

Problemas que ya costaron tiempo. Antes de tocar el arranque, el flasheo o los paquetes, revisa esta lista.

## Flasheo y arranque

- **SHA256 siempre antes de flashear.** Varios arranques fallidos venían de una verificación saltada o fallida.
- **Primer arranque con el NVMe desconectado**, para que U-Boot no se confunda al arrancar desde la microSD.
- **Kernel vendor 6.1** y no mainline (ADR-002).
- **microSD A2** para usarla como raíz: SanDisk Extreme de 64 GB (A2) mejor que la serie Endurance (sin A2) o la Extreme de 32 GB (solo A1).
- Herramientas: `dd` en Linux; balenaEtcher en Windows, que acepta `.xz` y verifica solo. `f3probe` para comprobar la capacidad real del NVMe y H2testw para detectar microSD falsificadas.

- **Las imágenes de BredOS traen UUID fijos** (vfat `773D-0F6F` y btrfs `ee5e96cb-…`). Dos dispositivos flasheados con imágenes de BredOS quedan con los mismos UUID y PARTUUID. No arranques nunca con dos sistemas BredOS conectados a la vez: o se borra uno, o se le cambian los UUID (`btrfstune -u`, `fatlabel -i`, `sgdisk -G`).

## Incidente: emergency mode al cerrar la caja

- **Síntoma**: al meter la placa en la caja, systemd entraba en emergency mode porque no encontraba la partición del NVMe por UUID.
- **Causa probable**: tornillo de retención del M.2 flojo o conector PCIe que perdía contacto por la flexión de la placa.
- **Arreglo**: añadir `nofail,x-systemd.device-timeout=10s` a la entrada `/data` de `fstab` y poner el campo de fsck a `0`.
- **Comprobado el 2026-11-28**: ese arreglo **no estaba aplicado**. La entrada `/data` seguía sin `nofail`. Tras cada cambio en `fstab`, verifícalo con `findmnt --verify` y reiniciando.
- **Pendiente**: el arreglo de fondo es mecánico (F7). `nofail` no sirve cuando la raíz está en el NVMe (F1), así que antes de migrar hay que asegurar la fijación del NVMe.

## fstab

- **Entradas duplicadas para el mismo punto de montaje**: systemd monta la primera e ignora el resto **sin dar error**. En julio, `/home` quedó en la microSD aunque ya se había copiado al NVMe. Comprueba siempre con `findmnt /home` (o el punto que sea) que el origen es el esperado.
- Usa `findmnt --verify` antes de reiniciar tras editar `fstab`.

## Red y acceso

- **Acceso por nombre (`cyberdeck.local`)** en lugar de reservar una IP, porque el deck irá cambiando de red. El deck ya publica su nombre con avahi. En el ThinkPad, firewalld (zona `public`) bloqueaba las respuestas mDNS: se arregla con `sudo firewall-cmd --permanent --zone=public --add-service=mdns && sudo firewall-cmd --reload`.
- En `~/.ssh/config`, `HostKeyAlias cyberdeck` hace que la huella del deck no dependa de la IP ni del nombre.
- Si una red bloquea el multicast (algunas WiFi públicas), usa `ssh deck-ip` o busca la IP en el propio deck con `ip -br a`.

## sudo

- En BredOS, `/etc/sudoers` tiene `%wheel ALL=(ALL:ALL) ALL` **después** de `@includedir /etc/sudoers.d`, y en sudoers gana la última regla que coincide. Una regla `NOPASSWD` puesta en `sudoers.d` queda anulada para los usuarios de `wheel`.
- `/etc/sudoers` no termina en salto de línea: si se le añade algo con `tee -a`, hay que meter antes un `\n`. Valida siempre una copia con `visudo -cf` antes de instalarla.

## USB

- **Con un hub USB suelto de repuesto, el RTL-SDR entra a 12 Mbit/s (full speed) y se desconecta solo varias veces** (2026-11-29, hub Huasheng `214b:7250`, puerto `1-1.3`). **No es el hub del deck** (CD-010, el que está pegado en la caja): se usó ese repuesto porque estaba libre. Conectado directo a la placa entra a 480 Mbit/s, **pero también se desconectó dos veces** a los 5 minutos de recibir (13:49), y `rtl_fm` se cerró. Sospechoso: el cable o el conector USB-C del propio RTL-SDR Blog V4. Comprueba siempre la velocidad con `lsusb -t`: el RTL-SDR necesita 480M. El hub CD-010 está pendiente de probar del mismo modo.

## Ventilador (toma `FAN` de la placa)

- **En BredOS (kernel `6.1.75-rkr3`) la toma `FAN` no da corriente.** El device tree tiene un nodo `pwm-fan` correcto (niveles 82/136/170/255, ligado a los puntos activos de 65/72/80 °C), pero apunta a **PWM1 (`pwm@fd8b0010`), que está en `status=disabled`**. El driver se queda en `pwm-fan: deferred probe pending`. Diagnosticado el 2026-11-29 leyendo `/proc/device-tree` (phandle `0x1c1`).
- `pwmchip0` = `pwm@fd8b0020` (PWM2, libre) y `pwmchip1` = `pwm@febd0020` (retroiluminación, "busy"). Ninguno es el del ventilador.
- Arreglo previsto: un overlay con `&pwm1 { status = "okay"; };`, cargado en el arranque. Pendiente de comprobar cómo admite overlays el `u-boot-update` de BredOS.
- Mientras tanto: ventilador directo a 5 V (pines 4 y 6 del conector de 40 pines).

## Paquetes y herramientas

- Mirror aarch64 de BlackArch incompleto: comprueba con `pacman -Sl blackarch | wc -l` y `pacman -Si <paquete>`, y compila si no está.
- SDR++ desde el mirror de BlackArch fallaba (mirror `ftp.halifax.rwth-aachen.de` con timeout en aarch64), así que se compila desde GitHub.
- Al compilar SDR++, `libairspy` falta: se resuelve desactivando las fuentes que no se usan con `-DOPT_BUILD_*_SOURCE=OFF`. `rtaudio` se instala con `sudo pacman -S rtaudio`. Comando que funcionó el 8 de agosto de 2026 (en una línea, sin `\`):
  ```
  cmake .. -DOPT_BUILD_AIRSPY_SOURCE=OFF -DOPT_BUILD_AIRSPYHF_SOURCE=OFF -DOPT_BUILD_BLADERF_SOURCE=OFF -DOPT_BUILD_HACKRF_SOURCE=OFF -DOPT_BUILD_LIMESDR_SOURCE=OFF -DOPT_BUILD_PLUTOSDR_SOURCE=OFF -DOPT_BUILD_SDRPLAY_SOURCE=OFF -DOPT_BUILD_AUDIO_SOURCE=OFF -DOPT_BUILD_RTL_SDR_SOURCE=ON -DOPT_BUILD_RTL_TCP_SOURCE=ON -DOPT_BUILD_SOAPY_SOURCE=ON -DOPT_BUILD_AUDIO_SINK=ON
  ```
  Alternativa sin compilar: el paquete `sdrpp` de BlackArch (nightly), visto en el repo en noviembre de 2026.
- Pega `make` y `make install` como **comandos separados**: un error de pegado los juntó en uno malformado.
- `uaccess` de udev no aplica por SSH: para el RTL-SDR hace falta una regla de grupo (`plugdev` o similar).
- `sudo -v` antes de pipelines largos: el PAM con huella bloquea en silencio a mitad.
- **No escribas contraseñas en el prompt.** Si `sudo` no la pide y la escribes igualmente, acaba en `.bash_history` en texto plano. Ya pasó una vez en el deck.
- No muevas los datos de un paquete a `/data` con un symlink (se hizo con `/usr/share/seclists`): `/usr` pasa a depender del NVMe y `pacman` se queja al actualizar. Mejor clonar las wordlists directamente en `/data`.

## WiFi

- **`wpa_supplicant` no sirve con el AP6256 (`brcmfmac`)**: se asocia, pero `Authentication … timed out` a los 10 s. Probado el 2026-11-29 con marcha atrás automática (script lanzado con `systemd-run`, que vuelve a `iwd` si no hay ping al router en 45 s). Se queda `iwd`.
- **`iwd` se cae con SIGSEGV** en BredOS (con `brcmfmac`/AP6256) cada vez que falla al conectar con una red, por ejemplo `DIGIFIBRA-PLUS-UAHk` con `connect-failed, status: 16`. Luego se reinicia y entra en otra red guardada. Hay varios coredumps el 2026-11-28/29. Solución prevista: `wifi.backend=wpa_supplicant` en NetworkManager, o quitar la red que falla.

- El AP6256 integrado (Broadcom) **no hace modo monitor ni inyección**, aunque `iw` liste "monitor". Hace falta un adaptador USB.

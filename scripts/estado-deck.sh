#!/usr/bin/env bash
# estado-deck.sh — diagnóstico de SOLO LECTURA del cyberdeck.
# Uso en el deck:          ./scripts/estado-deck.sh
# Uso desde el ThinkPad:   ssh deck 'bash -s' < scripts/estado-deck.sh | tee bitacora/estado-$(date +%F).txt
# No necesita root (algunas líneas dan más información con sudo).

set -u
sec()  { printf '\n== %s ==\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

sec "Sistema"
uname -srm
if [ -r /etc/os-release ]; then . /etc/os-release; echo "${PRETTY_NAME:-desconocido}"; fi
uptime -p 2>/dev/null || uptime

sec "Memoria"
free -h

sec "Almacenamiento"
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS 2>/dev/null || lsblk
root_src=$(findmnt -no SOURCE / 2>/dev/null || echo "?")
echo "Raíz montada desde: $root_src"
case "$root_src" in
  *nvme*)   echo "OK: raíz en NVMe (F1 hecha)" ;;
  *mmcblk*) echo "PENDIENTE: raíz en microSD (F1)" ;;
esac
echo "Entradas de fstab sin 'nofail' (excepto / y swap):"
awk '$1 !~ /^#/ && NF >= 4 && $2 != "/" && $3 != "swap" && $4 !~ /nofail/ {print "  " $0}' /etc/fstab 2>/dev/null

sec "Temperaturas"
for z in /sys/class/thermal/thermal_zone*; do
  [ -r "$z/temp" ] || continue
  awk -v t="$(cat "$z/type" 2>/dev/null)" '{printf "%-28s %5.1f °C\n", t, $1/1000}' "$z/temp"
done

sec "USB"
if have lsusb; then lsusb; else echo "lsusb no disponible (sudo pacman -S usbutils)"; fi

sec "RTL-SDR"
if have rtl_test; then echo "rtl-sdr: instalado"; else echo "rtl-sdr: NO instalado"; fi
if have lsusb; then
  lsusb | grep -iE '0bda:283[28]|rtl28' || echo "Dongle RTL-SDR no detectado en USB"
fi
if lsmod 2>/dev/null | grep -q '^dvb_usb_rtl28xxu'; then
  echo "AVISO: módulo dvb_usb_rtl28xxu cargado (debería estar en blacklist)"
else
  echo "OK: módulo DVB no cargado"
fi
for b in sdrpp rtl_433 readsb dump1090; do
  if have "$b"; then echo "$b: instalado"; else echo "$b: no instalado"; fi
done

sec "WiFi (soporte de modo monitor)"
# Ojo: que 'iw' liste "monitor" no garantiza que funcione (el AP6256 lo lista y no sirve).
# La prueba real es: sudo aireplay-ng --test <iface>
if have iw; then
  found=0
  for p in /sys/class/ieee80211/*; do
    [ -e "$p" ] || continue
    found=1
    phy=$(basename "$p")
    drv=$(basename "$(readlink -f "$p/device/driver" 2>/dev/null)" 2>/dev/null)
    if iw phy "$phy" info 2>/dev/null \
        | sed -n '/Supported interface modes/,/^[[:space:]]*[A-Z]/p' \
        | grep -q '\* monitor'; then mon="lista monitor"; else mon="sin monitor"; fi
    echo "$phy  driver=${drv:-?}  $mon"
  done
  [ "$found" -eq 1 ] || echo "No hay interfaces WiFi"
else
  echo "iw no disponible (sudo pacman -S iw)"
fi

sec "Herramientas de pentest"
for b in aircrack-ng hcxdumptool bettercap nmap tshark nfc-list; do
  if have "$b"; then echo "$b: instalado"; else echo "$b: no instalado"; fi
done
if grep -q '^\[blackarch\]' /etc/pacman.conf 2>/dev/null; then
  echo "Repo BlackArch: configurado"
else
  echo "Repo BlackArch: NO configurado"
fi

sec "Conocimiento offline (F6)"
if have docker; then
  docker --version
  systemctl is-active --quiet docker 2>/dev/null && echo "docker: activo" || echo "docker: inactivo"
else
  echo "docker: no instalado"
fi
if have kiwix-serve; then echo "kiwix-serve: instalado"; else echo "kiwix-serve: no instalado"; fi

echo
echo "Fin del diagnóstico: $(date '+%F %T')"

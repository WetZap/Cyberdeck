#!/usr/bin/env bash
# prueba-autonomia.sh — prueba de autonomía de F2 con el power bank. No necesita sudo.
# Uso en el deck:  ./prueba-autonomia.sh reposo | uso
#   reposo : el sistema encendido sin carga; la pantalla con su ahorro de energía normal.
#   uso    : uso típico. Pantalla siempre encendida (sin DPMS), RTL-SDR recibiendo FM
#            de forma continua (rtl_fm a /dev/null) y una carga ligera de CPU
#            (1 núcleo al 30 %).
# El registro (servicio registro-deck) anota una línea cada 30 s en /data/medidas/registro.csv.
# La última línea antes del corte marca el fin de la batería: se calcula con resumen-autonomia.py.
set -u
MODO=${1:-}
D=/data/medidas
case "$MODO" in reposo|uso) ;; *) echo "Uso: $0 reposo|uso"; exit 1;; esac
systemctl is-active --quiet registro-deck || { echo "El servicio registro-deck no está activo"; exit 1; }

echo "autonomia_${MODO},$(date -Is),$(cut -d. -f1 /proc/uptime),$(cut -c1-8 /proc/sys/kernel/random/boot_id)" >> "$D/pruebas-autonomia.txt"

if [ "$MODO" = uso ]; then
  # Pantalla siempre encendida (sesión X de :0 del propio usuario)
  DISPLAY=:0 xset -dpms s off 2>/dev/null || echo "Aviso: no se pudo desactivar DPMS (¿hay sesión gráfica en :0?)"
  # SDR recibiendo FM de forma continua (100 MHz); las muestras se descartan
  setsid nohup rtl_fm -f 100M -M wbfm -s 200k -r 48k - > /dev/null 2> "$D/rtl_fm-autonomia.log" < /dev/null &
  # Carga ligera: 1 núcleo al 30 %
  setsid nohup stress-ng --cpu 1 --cpu-load 30 --timeout 0 > /dev/null 2>&1 < /dev/null &
fi
echo "Prueba '$MODO' en marcha desde $(date '+%H:%M'). Deja el deck en el power bank hasta que se apague."

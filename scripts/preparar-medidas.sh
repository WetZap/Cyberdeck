#!/usr/bin/env bash
# preparar-medidas.sh — prepara el deck para las pruebas de F2 (carga y autonomía).
# Uso (pide sudo una vez):  scp scripts/preparar-medidas.sh deck: && ssh -t deck sudo bash preparar-medidas.sh
# Qué hace:
#   1. Instala stress-ng y rtl-sdr.
#   2. Blacklist del driver DVB y regla udev para el RTL-SDR por grupo plugdev (el uaccess no aplica por SSH).
#   3. Instala el registrador /usr/local/bin/registro-deck.sh como servicio (una línea cada 30 s en /data/medidas/).
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Ejecútalo con sudo"; exit 1; }
U=cyberdeck

pacman -S --needed --noconfirm stress-ng rtl-sdr

# RTL-SDR: el driver DVB del kernel no debe quedarse con el dongle
echo 'blacklist dvb_usb_rtl28xxu' > /etc/modprobe.d/blacklist-rtlsdr.conf
modprobe -r dvb_usb_rtl28xxu 2>/dev/null || true
getent group plugdev >/dev/null || groupadd plugdev
usermod -aG plugdev "$U"
cat > /etc/udev/rules.d/20-rtlsdr.rules <<'EOF'
# RTL2832U (RTL-SDR): acceso por grupo, también por SSH
SUBSYSTEM=="usb", ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="2838", GROUP="plugdev", MODE="0660"
SUBSYSTEM=="usb", ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="2832", GROUP="plugdev", MODE="0660"
EOF
udevadm control --reload-rules && udevadm trigger --subsystem-match=usb

# Registrador: CSV cada 30 s. Sobrevive a reinicios; boot_id permite ver cortes de corriente.
install -d -o "$U" -g "$U" /data/medidas
cat > /usr/local/bin/registro-deck.sh <<'EOF'
#!/usr/bin/env bash
F=/data/medidas/registro.csv
[ -s "$F" ] || echo "fecha,uptime_s,boot,temp_soc_c,temp_big0_c,freq_big_mhz,carga_1m,mem_usada_mb" > "$F"
B=$(cut -c1-8 /proc/sys/kernel/random/boot_id)
t() { for z in /sys/class/thermal/thermal_zone*; do [ "$(cat "$z/type")" = "$1" ] && { awk '{printf "%.1f", $1/1000}' "$z/temp"; return; }; done; echo NA; }
while true; do
  f=$(cat /sys/devices/system/cpu/cpu4/cpufreq/scaling_cur_freq 2>/dev/null || echo 0)
  echo "$(date -Is),$(cut -d. -f1 /proc/uptime),$B,$(t soc-thermal),$(t bigcore0-thermal),$((f/1000)),$(cut -d' ' -f1 /proc/loadavg),$(free -m | awk '/^Mem:/{print $3}')" >> "$F"
  sync "$F"
  sleep 30
done
EOF
chmod 755 /usr/local/bin/registro-deck.sh
cat > /etc/systemd/system/registro-deck.service <<'EOF'
[Unit]
Description=Registro de temperatura, frecuencia y carga del deck (F2)
After=local-fs.target

[Service]
ExecStart=/usr/local/bin/registro-deck.sh
User=cyberdeck
Restart=always

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now registro-deck.service

echo "LISTO: stress-ng $(stress-ng --version | awk '{print $3}'), rtl-sdr, regla udev y registro-deck activo"

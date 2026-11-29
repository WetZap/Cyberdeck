#!/usr/bin/env python3
"""resumen-autonomia.py — calcula la autonomía a partir del registro del deck.

Uso en el ThinkPad, tras volver a encender el deck con el cargador:
    scp deck:/data/medidas/registro.csv deck:/data/medidas/pruebas-autonomia.txt /tmp/
    python3 scripts/resumen-autonomia.py /tmp/registro.csv /tmp/pruebas-autonomia.txt

Para cada prueba toma el arranque (boot) en que empezó y mide desde el inicio hasta
la última muestra de ese arranque, que es cuando se cortó la batería.
"""
import csv
import sys

registro, pruebas = sys.argv[1], sys.argv[2]
rows = list(csv.DictReader(open(registro)))
for linea in open(pruebas):
    nombre, fecha, uptime_ini, boot = linea.strip().split(",")
    r = [x for x in rows if x["boot"] == boot and int(x["uptime_s"]) >= int(uptime_ini)]
    if not r:
        print(f"{nombre}: sin muestras para el arranque {boot}")
        continue
    seg = int(r[-1]["uptime_s"]) - int(uptime_ini)
    tmax = max(float(x["temp_big0_c"]) for x in r)
    print(f"{nombre} (inicio {fecha}): {seg // 3600} h {seg % 3600 // 60} min "
          f"({len(r)} muestras, última {r[-1]['fecha']}, big0 máx {tmax:.1f} °C)")

# Refrigeración

## Montaje actual

- Bloque de cobre sobre el SoC y ventilador de 5 V de 30×30×7,5 mm (CD-008) soplando sobre él.
- Provisional: el ventilador va a los **pines 4 (5 V) y 6 (GND)** del conector de 40 pines y gira siempre. La toma `FAN` de la placa no da corriente en BredOS (ver `docs/aprendizajes.md`, "Ventilador").

## Prueba comparativa (2026-11-29, fuera de la caja, con el power bank)

Misma carga en las dos: `stress-ng --cpu 8 --hdd 1 --hdd-bytes 1G` + `rtl_test -s 2400000` + pantalla, 30 minutos.

| Temperatura máxima de los núcleos grandes por tramo | 0–5 | 5–10 | 10–15 | 15–20 | 20–25 | 25–30 min |
| --- | --- | --- | --- | --- | --- | --- |
| Solo bloque de cobre | 83,2 | 87,7 | 87,7 | 90,3 | 91,2 | 91,2 °C |
| Con ventilador de 30 mm | 68,4 | 69,3 | 70,2 | 70,2 | 71,2 | 69,3 °C |

| | Sin ventilador | Con ventilador |
| --- | --- | --- |
| Máximo de los núcleos grandes | 91,2 °C | **71,2 °C** |
| Máximo del SoC | 88,6 °C | **67,5 °C** |
| Muestras con recorte (< 2304 MHz) | 45 de 57 | **0 de 56** |
| `stress-ng` / muestras SDR perdidas | 0 fallos / 0 | 0 fallos / 0 |

**Conclusión**: el ventilador de 30 mm baja unos 20 °C y elimina el recorte de frecuencia. Con el ventilador se estabiliza en unos 70 °C. **Para la placa no hace falta comprar nada.**

Datos: `bitacora/medidas/registro-2026-11-29-carga.csv` (arranque `6de40869` sin ventilador y `af8baf99` con ventilador) y `stress-2026-11-29*.log`.

## Pendiente

- **Caja cerrada (F7)**: repetir la prueba con la caja cerrada. El ventilador de 30 mm solo mueve aire dentro de la caja: probablemente haga falta una entrada y una salida de aire (rejillas o un segundo ventilador de 40–50 mm) para sacar el calor afuera.
- **Control por temperatura**: overlay `&pwm1 { status = "okay"; }` para que la toma `FAN` funcione y el ventilador solo gire por encima de 65 °C. Así hace menos ruido y gasta menos batería en reposo.

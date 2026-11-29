# Alimentación

## Cadena actual

```
JUOVI 20000 mAh 45 W ──USB-C PD──▶ Geekworm Pi5-5V5APD ──5 V / 5 A──▶ Orange Pi 5 Pro
                                          │                              ├─ NVMe
                                          └─ EN ◀── pulsador de panel    ├─ RTL-SDR / hub USB
                                             (F2, ADR-003)               └─ pantalla 7" táctil
```

## Perfiles del power bank (etiqueta del JUOVI, 2026-11-29)

| Puerto | Salida |
| --- | --- |
| USB-C 1 / 2 | 5 V / 9 V 3 A, 12 V 3 A, 15 V 3 A, 20 V 2,25 A, PPS 3,3–11 V 4 A |
| USB-A | 5 V / 9 V 3 A, 10 V 2,5 A, 12 V 2,5 A |

Hay 12 V.

## Encender y apagar (ADR-007)

1. **Encender**: interruptor del Geekworm en ON y luego botón del power bank.
2. **Apagar**: `sudo poweroff`. Cuando se apaguen los LED de la placa y de la pantalla, interruptor del Geekworm en **OFF**: el power bank se corta solo.

Si no se baja el Geekworm, el power bank sigue dando corriente a la placa apagada.

## Prueba de carga (2026-11-29, fuera de la caja)

30 min de `stress-ng --cpu 8 --hdd 1 --hdd-bytes 1G` + `rtl_test -s 2400000` + pantalla encendida, todo con el power bank (empieza al 95 %):

- **Sin reinicios ni cortes**: el Geekworm y el power bank aguantan la carga máxima.
- `stress-ng`: 9 procesos correctos y 0 fallos. RTL-SDR: 0 muestras perdidas por millón.
- **Temperatura**: el núcleo grande sube de 83 °C (min 0–5) a **91,2 °C** (min 20–30). Puntos de disparo del SoC: pasivo a 75 y 85 °C, crítico a 115 °C. Hay puntos activos (65/72/80 °C) para un ventilador PWM, pero **no hay ningún ventilador registrado**.
- **Recorte por calor**: los núcleos grandes bajan de 2304 a 2208 MHz en 45 de 57 muestras.
- Datos: `bitacora/medidas/registro-2026-11-29-carga.csv` y `stress-2026-11-29.log`.

## Autonomía en uso típico (2026-11-29)

- `scripts/prueba-autonomia.sh uso`: pantalla siempre encendida, 1 núcleo al 30 %, WiFi conectada y RTL-SDR con `rtl_fm`. Power bank al 100 %, deck fuera de la caja y sin ventilador.
- **5 h 25 min** (13:42 → 19:07). 653 muestras sin huecos, temperatura máx. 50,8 °C y media 48,0 °C. El final es un corte seco, sin apagado ordenado.
- **El power bank corta con ~20 % en su indicador** (marcaba 22 % unos 5 min antes del corte). A efectos prácticos, ~20 % = agotado.
- ⚠️ El RTL-SDR (directo a la placa) se desconectó dos veces a las 13:49 y `rtl_fm` se cerró (`async read returned: -1`). Durante casi toda la prueba estuvo conectado pero sin recibir. Con el SDR activo (+1–1,5 W), la autonomía estimada es de ~4,5–5 h (no medido).
- Datos: `bitacora/medidas/registro-2026-11-29-carga.csv` (arranque `8ed3c1cb`) y `pruebas-autonomia.txt`.

## Pendiente de medir (F2)

| Medida | Cómo | Valor |
|---|---|---|
| PDOs del power bank | Etiqueta | Ver tabla de arriba |
| Consumo en reposo | Medidor USB en la entrada | |
| Consumo con `stress-ng --cpu 8` + NVMe + SDR | Ídem, 30 min | Sin medidor USB. Estabilidad OK (ver arriba) |
| Autonomía en reposo | Cronometrar de 100 % a apagado | |
| Autonomía en uso típico | `prueba-autonomia.sh uso` | **5 h 25 min** (2026-11-29). El SDR solo recibió los primeros 5 min (ver abajo) |

## Apagado automático del power bank (observado el 2026-11-28)

- **Síntoma**: tras apagar con el interruptor del Geekworm, volver a encenderlo no hace nada. Funciona otra vez al pulsar el botón del power bank o al desenchufar y volver a enchufar el USB-C.
- **Causa probable**: el power bank corta su salida cuando la carga baja de cierto umbral (apagado por bajo consumo). Con el Geekworm desactivado casi no hay consumo, así que la batería se apaga sola. Con un cargador de pared no pasa. El Geekworm no falla.
- **Confirmado el 2026-11-29**: los LED del power bank se apagan casi al instante al cortar el Geekworm.
- **Consecuencia para ADR-003**: el pulsador en el pin EN no puede despertar la batería. Se revisa en F2.

## Notas

- El consumo del RTL-SDR y del adaptador WiFi puede desestabilizar el bus USB. Si hay desconexiones, conectarlos al hub autoalimentado.
- La caja es de plástico (CD-014), así que no apantalla las antenas y pueden ir dentro. Sacarlas por pasamuros SMA sigue siendo opcional, por comodidad o para tener más alcance.

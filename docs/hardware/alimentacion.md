# Alimentación

## Cadena actual

```
JUOVI 20000 mAh 45 W ──USB-C PD──▶ Geekworm Pi5-5V5APD ──5 V / 5 A──▶ Orange Pi 5 Pro
                                          │                              ├─ NVMe
                                          └─ EN ◀── pulsador de panel    ├─ RTL-SDR / hub USB
                                             (F2, ADR-003)               └─ pantalla SH080
```

## Pendiente de medir (F2)

| Medida | Cómo | Valor |
|---|---|---|
| PDOs del power bank | Medidor USB-C PD (o probar triggers de 9/12/15/20 V) | |
| Consumo en reposo | Medidor USB en la entrada | |
| Consumo con `stress-ng --cpu 8` + NVMe + SDR | Ídem, 30 min | |
| Autonomía en reposo | Cronometrar de 100 % a apagado | |
| Autonomía en uso típico | Ídem, con la pantalla encendida y el SDR recibiendo | |

## Notas

- El consumo del RTL-SDR y del adaptador WiFi puede desestabilizar el bus USB. Si hay desconexiones, conectarlos al hub autoalimentado.
- La caja metálica apantalla las antenas: sacarlas por pasamuros con conectores SMA.

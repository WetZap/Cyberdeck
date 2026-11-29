# ADR-007 — Encendido con el botón del power bank, sin pulsador de panel

- **Estado**: propuesta (2026-11-29). Se acepta si pasa la prueba de apagado (abajo).
- **Sustituye a**: ADR-003 (pulsador en el pin EN del Geekworm).

## Contexto

- El power bank JUOVI corta su salida **casi al instante** cuando la carga baja de su umbral (observado el 2026-11-28/29). Un pulsador en el pin EN del Geekworm apaga el deck, pero no puede volver a encenderlo: hay que pulsar el botón del power bank.
- Etiqueta del JUOVI: USB-C 1/2 de salida 5 V/9 V 3 A, 12 V 3 A, 15 V 3 A, 20 V 2,25 A y PPS 3,3–11 V 4 A. USB-A de salida 5 V/9 V 3 A, 10 V 2,5 A, 12 V 2,5 A. **Hay 12 V**, así que el riesgo de ADR-003 sobre la falta de ese perfil desaparece.

## Decisión

- **Encender**: botón del power bank. El interruptor del Geekworm se queda siempre en ON.
- **Apagar**: `poweroff` desde el sistema. Cuando la placa se apaga, el consumo cae y el power bank se corta solo, así que no gasta batería en reposo.
- El interruptor del Geekworm queda solo como corte de mantenimiento o emergencia.
- El pulsador de panel (CD-006) no se usa. No hay que soldar nada.

## Prueba que lo valida

1. Con el interruptor del Geekworm en ON, pulsar el botón del power bank → el deck arranca.
2. `sudo poweroff` → a los pocos segundos de apagarse la placa, los LED del power bank se apagan solos.
3. Repetir el paso 2 con la pantalla conectada (si la pantalla mantiene consumo en espera, el power bank podría no cortar).

## Consecuencias

- (+) Sin soldaduras ni lógica de enclavamiento. Consumo cero en reposo.
- (−) El botón del power bank tiene que quedar accesible desde fuera de la caja (hueco o varilla). Se resuelve en F7.
- (−) Si el paso 2 falla (la placa apagada sigue consumiendo por encima del umbral), el power bank no se corta y gasta batería: habría que cortar con el interruptor del Geekworm después de `poweroff`.

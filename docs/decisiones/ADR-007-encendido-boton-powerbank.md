# ADR-007 — Encendido con el botón del power bank, sin pulsador de panel

- **Estado**: aceptada (2026-11-29), con el procedimiento de apagado corregido tras la prueba.
- **Sustituye a**: ADR-003 (pulsador en el pin EN del Geekworm).

## Contexto

- El power bank JUOVI corta su salida **casi al instante** cuando la carga baja de su umbral (observado el 2026-11-28/29). Un pulsador en el pin EN del Geekworm apaga el deck, pero no puede volver a encenderlo: hay que pulsar el botón del power bank.
- Etiqueta del JUOVI: USB-C 1/2 de salida 5 V/9 V 3 A, 12 V 3 A, 15 V 3 A, 20 V 2,25 A y PPS 3,3–11 V 4 A. USB-A de salida 5 V/9 V 3 A, 10 V 2,5 A, 12 V 2,5 A. **Hay 12 V**, así que el riesgo de ADR-003 sobre la falta de ese perfil desaparece.

## Decisión

- **Encender**: interruptor del Geekworm en ON y, después, botón del power bank.
- **Apagar**: `poweroff` desde el sistema y, cuando se apaguen los LED de la placa y de la pantalla, interruptor del Geekworm en OFF. El power bank se corta solo al instante.
- **No se usa el modo de baja corriente del power bank**, a propósito: el corte automático protege la batería si el deck se queda sin carga.
- El pulsador de panel (CD-006) no se usa. No hay que soldar nada.

## Prueba que lo valida (hecha el 2026-11-29)

1. Con el interruptor del Geekworm en ON, pulsar el botón del power bank → el deck arranca.
2. `sudo poweroff` → a los pocos segundos de apagarse la placa, los LED del power bank se apagan solos.
3. Repetir el paso 2 con la pantalla conectada (si la pantalla mantiene consumo en espera, el power bank podría no cortar).

**Resultado**:
- Paso 1: correcto. Arrancan la placa y la pantalla.
- Paso 2: **no se corta solo**. Tras `poweroff` se apagan los LED de la placa y de la pantalla, pero el Geekworm sigue encendido: la placa apagada más el Geekworm consumen por encima del umbral del power bank. Al pasar el Geekworm a OFF, el power bank se corta al instante.
- Con el Geekworm en OFF y el power bank cortado, volver a ON no enciende nada hasta pulsar el botón del power bank (comportamiento esperado).

## Consecuencias

- (+) Sin soldaduras ni lógica de enclavamiento. Consumo cero en reposo.
- (−) El botón del power bank tiene que quedar accesible desde fuera de la caja (hueco o varilla). Se resuelve en F7.
- (−) Ha pasado lo previsto: tras `poweroff` hay que cortar a mano con el interruptor del Geekworm. **Si se olvida, el power bank sigue alimentando la placa apagada** y se descarga poco a poco (consumo sin medir).
- (−) Tanto el botón del power bank como el interruptor del Geekworm tienen que quedar accesibles desde fuera de la caja (F7).

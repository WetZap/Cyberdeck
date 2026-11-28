# Objetivo del cyberdeck

## En una frase

Un equipo portátil, casero y autónomo con batería para practicar **pentest**, **SDR** y **ciberseguridad** en general, que además lleva una **biblioteca de conocimiento offline** sin depender de internet ni de IA y sirve de **centro de desarrollo para ESP32**, con los que se montarán proyectos junto al deck.

## Casos de uso (lo que tiene que poder hacer)

| # | Caso de uso | Cómo se comprueba que funciona |
|---|---|---|
| CU1 | Auditar mi propia red WiFi: modo monitor, captura de handshake y prueba de inyección | `aireplay-ng --test` correcto con el adaptador USB; handshake de mi red capturado y crackeado con un diccionario de prueba |
| CU2 | Reconocimiento de red cableada y WiFi (nmap, wireshark/tshark, bettercap) | Mapa de mi LAN generado desde el deck |
| CU3 | Recibir y analizar RF con el RTL-SDR (FM, ADS-B, 433 MHz) | Audio FM demodulado en SDR++, aviones decodificados (dump1090/readsb) y un mando de 433 MHz decodificado con rtl_433 |
| CU4 | Leer, analizar y clonar tarjetas RFID/NFC propias | PN532 con libnfc leyendo una MIFARE Classic propia; lectura de 125 kHz |
| CU5 | Consultar conocimiento offline desde el deck **y desde el móvil** por el hotspot del deck | Wikipedia en español, mapas de España, CyberChef y notas accesibles sin conexión |
| CU6 | Funcionar a batería y aguantar transporte | Autonomía medida ≥ 2 h en uso típico; arranca bien 5 veces seguidas tras moverlo |
| CU7 | Centro de desarrollo para ESP32: compilar, flashear y depurar por USB-serie, también sin internet | Con la WiFi del deck desactivada, un firmware de prueba se compila y se flashea en un ESP32 y un ESP32-S3, y su salida se ve en el monitor serie |

## Requisitos no funcionales

- **Portátil**: todo dentro de la caja de plástico, sin cables sueltos por fuera salvo antenas.
- **Autónomo**: alimentado con el power bank y encendido y apagado desde un interruptor de panel.
- **Reproducible**: configs y scripts en este repo, de forma que reinstalar desde cero sea seguir pasos documentados.
- **Económico**: se reutiliza lo que ya hay. Cada compra nueva se justifica contra un caso de uso.

## Lo que NO es (fuera de alcance)

- No es host de IA local ni del asistente Jarvis: con 4 GB de RAM y alimentación por batería no tiene sentido.
- No es un servidor encendido 24/7.
- No es un dispositivo de mano tipo Flipper. Los proyectos con ESP32 se **desarrollan** desde el deck (CU7), pero son proyectos aparte, con su propio repo.
- No transmite RF fuera de lo legal: nada de emitir en la banda de FM comercial ni de interferir.

## Definición de "terminado" (v1.0)

Los siete casos de uso pasan su prueba **con la caja cerrada y a batería**, y el README tiene fotos y el diagrama de conexiones.

## Marco legal (España, resumen práctico)

- Recibir RF es en general libre. Divulgar o usar el contenido de comunicaciones ajenas no lo es.
- Emitir solo en bandas ICM (433/868 MHz, 2,4 GHz) dentro de los límites de potencia de los equipos homologados.
- Ataques WiFi, de red o RFID solo contra equipos propios o con autorización por escrito (art. 197 bis del Código Penal).

# Cyberdeck WetZap

Cyberdeck casero y portátil dentro de una caja de herramientas de plástico, para **pentest**, **SDR**, **conocimiento offline** y **desarrollo con ESP32**.

> Estado: en construcción. Fase actual en [ROADMAP.md](ROADMAP.md).

## Hardware

| Bloque | Componente |
|---|---|
| Cómputo | Orange Pi 5 Pro (RK3588S, 4 GB) |
| Almacenamiento | NVMe de 2 TB + microSD de arranque |
| Energía | Power bank USB-C PD de 45 W → Geekworm Pi5-5V5APD |
| Pantalla | Táctil de 7" a 1280×800 (HDMI + USB-C) |
| RF | RTL-SDR (RTL2832U) |
| WiFi pentest | TL-WN823N (RTL8192EU) y Archer T3U Plus (RTL8812BU), por probar en F4 |
| RFID/NFC | PN532 + lector de 125 kHz (por comprar) |

Inventario completo: [inventario/inventario.csv](inventario/inventario.csv)

## Software

BredOS (Arch Linux ARM), kernel vendor 6.1 y overlay de BlackArch. Los motivos están en [docs/decisiones/](docs/decisiones/).

## Qué puede hacer (objetivo v1.0)

Ver [docs/objetivo.md](docs/objetivo.md): auditoría WiFi y de red, recepción SDR (FM, ADS-B, 433 MHz), RFID/NFC y biblioteca offline (Wikipedia, mapas, CyberChef), todo a batería.

## Aviso

Proyecto educativo. Las pruebas de seguridad se hacen solo sobre equipos y redes propios o con autorización expresa. En RF solo se recibe, o se emite dentro de los límites legales.

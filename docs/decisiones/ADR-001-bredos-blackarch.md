# ADR-001 — BredOS con overlay de BlackArch como sistema base

- **Estado**: aceptada (sep 2026)
- **Contexto**: hace falta un SO aarch64 para el RK3588S con buen soporte de hardware y acceso a herramientas de pentest.
- **Opciones evaluadas**:
  - Kali, Parrot y Armbian mainline: incompatibles o poco fiables en el RK3588S.
  - Armbian Debian 13 con Kali en contenedor Docker: llegó a explorarse y se abandonó por complejidad.
  - **BredOS (Arch Linux ARM) + BlackArch**: es la elegida.
- **Decisión**: BredOS como base y BlackArch como repositorio adicional, instalando herramientas de forma selectiva.
- **Consecuencias**:
  - (+) Mismo ecosistema que el host (Arch/EndeavourOS): pacman, yay, AUR.
  - (−) El mirror aarch64 de BlackArch está incompleto, así que algunas herramientas hay que compilarlas.
  - (−) Project N.O.M.A.D. está pensado para Debian: ver ADR-005.

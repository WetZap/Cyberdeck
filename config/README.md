# Configuración del deck

Copias versionadas de los archivos de configuración del deck. La ruta de cada archivo replica la del sistema:

```
config/
├── etc/fstab
├── etc/modprobe.d/blacklist-rtlsdr.conf
└── etc/udev/rules.d/…
```

Reglas:

- Si cambias un archivo en el deck, cópialo aquí en el mismo commit: `scp deck:/etc/fstab config/etc/fstab`
- **No subas secretos**: claves WiFi, claves SSH, tokens. `.gitignore` excluye los patrones habituales, pero revisa igualmente antes de cada commit.
- Los archivos de este directorio son de referencia. No se despliegan automáticamente.

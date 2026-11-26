# Inventario

`inventario.csv` es la **única fuente de verdad** sobre qué hardware existe y en qué estado está.

## Columnas

| Columna | Valores | Notas |
|---|---|---|
| `id` | `CD-NNN` | No se reutilizan ids aunque una pieza se descarte |
| `categoria` | computo, almacenamiento, energia, pantalla, refrigeracion, conectividad, wifi, rf, rfid, herramienta, carcasa, cableado | |
| `estado` | `por_comprar`, `pedido`, `en_mano`, `instalado`, `descartado`, `por_verificar` | `por_verificar` = no se sabe si existe o dónde está |
| `verificado` | `si` / `no` | `si` solo después de tenerla físicamente en la mano en el inventario de F0 |
| `caso_uso` | CU1…CU6, `todos` o vacío | Si queda vacío tras F5, la pieza sobra para este proyecto |
| `ubicacion` | caja, cajón, etc. | |

## Reglas

- Comprar o recibir una pieza → nueva fila o cambio de `estado`, en el mismo commit que el trabajo relacionado.
- Una pieza que no apunta a ningún caso de uso pasa a `descartado`, con una nota que diga a qué otro proyecto va.
- Consulta rápida: `column -s, -t < inventario.csv | less -S`

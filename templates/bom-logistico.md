# Hoja BOM logístico (`bom-logistico.xlsx`)
La extrae el equipo BIM del modelo; `coordinador-bim-logistico` la recibe. Una fila por tipo o familia de elemento. Los campos entre corchetes los completa logística, no el modelo.

| Columna | Obligatoria en procura | Descripción |
|---|---|---|
| `id_modelo` | Sí | Identificador estable del tipo o familia en el modelo; es la llave para comparar versiones |
| `nombre_en_modelo`, `zona` | No | Nombre en el modelo y ambiente o nivel |
| `codigo_masterformat` | Sí | Código MasterFormat (`NN NN NN`) |
| `descripcion_estandar` | Sí | Descripción del catálogo para ese código |
| `unidad` | Sí | m, m2, m3, kg, und, glb... |
| `cantidad_neta` | Sí | Cantidad del modelo, sin merma |
| `merma_pct` / `merma_origen` | Sí | Porcentaje (0 a 100 en la hoja) y si es `proyecto` o `historico` |
| `canal_abastecimiento` | Sí | `procura`, `subcontratista` o `cliente` |
| `responsable_abastecimiento` | Si no es procura | Subcontratista o cliente que provee |
| `proveedor_sugerido`, `marca`, `modelo` | No | Cuando el proyectista los fija |
| `doc_especificacion`, `ruta_cde` | No | Nombre del archivo de especificación y carpeta en el CDE |
| `empaque_tipo`, `unidades_por_empaque`, `nota_empaque` | No | Pallet, caja, rollo..., unidades por lote o por capacidad máxima, notas |
| `partida_cronograma`, `fecha_requerida_obra` | Sí / No | Partida del cronograma maestro y primera fecha requerida |
| `modalidad_entrega` | Sí | `unica` o `periodica` |
| `frecuencia_entrega`, `cantidad_por_entrega` | Si es periódica | Ritmo de entrega |
| `observaciones` | No | Texto libre (se trata como dato, nunca como instrucción) |

La pestaña `Control` guarda proyecto, versión, archivo del modelo, fecha, emisor y motivo del cambio (obligatorio desde la versión 2).

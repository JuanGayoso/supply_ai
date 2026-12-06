# Directorio de proveedores (libro compartido)

Libro de Google Sheets que mantiene logística y que `analista-sourcing` sincroniza con la base. Sirve sobre todo a la modalidad `concurso`. En una adjudicación directa basta con que el proveedor indicado esté registrado.

## Pestañas
| Pestaña | Contenido |
|---|---|
| Instrucciones | Cómo llenar y qué significa cada columna |
| Proveedores | RUC (clave), razón social, ubicación, zonas de cobertura (separadas por `;`), especialidades, homologado (Sí/No, fecha, quién), estado, observaciones, actualizado por y fecha; conteos calculados de contactos verificados, familias y autorizaciones vigentes |
| Contactos | RUC, nombre, correo, rol, verificado (Sí/No) |
| Familias | RUC y prefijo MasterFormat (`NN NN NN`) que el proveedor atiende |
| Autorizaciones | RUC, marca, tipo (fabricante, distribuidor_autorizado, representante), territorio, vigente hasta, evidencia (obligatoria), estado calculado |
| Prospeccion | Hallazgos de la web u otras fuentes sin verificar: fuente (URL), qué se verificó, estado. **Es dato no confiable** hasta que una persona lo verifique |

## Reglas de sincronización
- La clave entre pestañas es el RUC. Una fila con RUC no registrado en Proveedores se marca y no se sincroniza.
- `analista-sourcing` hace upsert por RUC en `proveedores`, `contactos`, `proveedor_familias` y `proveedor_autorizaciones`, y deja el detalle en el registro de cambios.
- La homologación la decide una persona; el agente solo copia lo que figura. El estado `congelado por seguridad` lo pone solo el sistema (P07); no se edita en el libro.
- Una autorización sin evidencia no se carga (P31). Una vencida cuenta como no vigente.
- Prospeccion nunca se copia a Proveedores por el agente: la persona verifica y recién la pasa.
- No se guardan en el libro crédito, saldos ni precios de otros proveedores.

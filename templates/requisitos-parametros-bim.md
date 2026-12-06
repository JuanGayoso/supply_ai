# Requisitos de parámetros del modelo BIM para logística
Anexo para el BEP/IPR del proyecto {{proyecto}}. Lo emite `coordinador-bim-logistico` cuando la revisión del BEP/IPR (`v_bim_faltantes`) encuentra parámetros obligatorios sin definir.

## 1. Resultado de la revisión
| Parámetro | ¿Definido en el BEP/IPR? | Referencia (documento y sección) | Observación |
|---|---|---|---|
Parámetros obligatorios (solo lo que únicamente el modelo sabe): `id_modelo`, `codigo_masterformat`, `cantidad_neta`, `fecha_requerida_obra`, `canal_abastecimiento`.
Parámetros opcionales: descripción estándar, unidad y merma (salen del catálogo), partida del cronograma, modalidad de entrega, marca y modelo, proveedor sugerido, archivo de especificación, empaque, ritmo de entrega.

## 2. Lo que se pide al equipo BIM
Para cada parámetro faltante: nombre del parámetro en el modelo, a qué categorías o tipos se aplica, quién lo llena (modelador, especialista, logística), en qué hito del modelo debe estar completo y cómo se verificará (regla de control del modelo).

## 3. Entrega
- Formato: `templates/bom-logistico.xlsx` (una fila por tipo o familia de elemento).
- Ubicación: carpeta de logística en el CDE del proyecto, con el nombre `BOM_{{proyecto}}_vNN.xlsx`.
- Frecuencia: hito de diseño acordado y cada cambio de diseño o reprogramación.
- Cada versión nueva indica el motivo del cambio y el modelo del que sale.

## 4. Criterio de aceptación
El BOM se considera utilizable cuando `v_bom_pendientes` no muestra ítems de procura con campos faltantes y una persona de logística lo valida.

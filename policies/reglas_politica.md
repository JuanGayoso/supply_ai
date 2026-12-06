# Reglas de política verificables
Se implementan como SQL o código; el LLM solo las consulta. Dos tipos:
- **Bloqueo:** protege dinero, seguridad o la integridad del dato. La acción no avanza hasta resolverla.
- **Alerta:** informa y recomienda; no detiene el trabajo. La persona decide.

Los identificadores se mantienen estables: P24 y P27 se fusionaron en P23 y P26.

| ID | Regla | Tipo | Acción |
|----|-------|------|--------|
| P01 | Precio unitario mayor que el mejor precio histórico comparable (mismo ítem, ventana de fecha, volumen ajustado) más un umbral | Alerta | Proponer texto de negociación |
| P02 | La oferta omite ítems o especificaciones del documento del paquete | Alerta | Estado `NO_HOMOLOGADA`; consulta al proveedor |
| P03 | Condición ofertada peor que las `condiciones_cerradas` vigentes con ese proveedor | Alerta | Alertar y proponer ajuste |
| P04 | Recomendación solo por precio con diferencias relevantes en plazo, alcance, garantía, calidad o riesgo (ruta completa; en estándar basta la comparación simple) | Bloqueo | Exigir CBA |
| P05 | Costo con merma superior al monto del paquete (`v_presupuesto_paquete`), o monto adjudicado mayor que el presupuesto | Alerta | Análisis de brechas |
| P06 | Compras al mismo proveedor y rubro en ventana corta que evitan un umbral de aprobación | Alerta | Alerta de fraccionamiento |
| P07 | Proveedor con alerta de seguridad alta sin liberar | Bloqueo | Excluir de invitados y comparativos |
| P08 | El mismo usuario o agente propone y aprueba | Bloqueo | Bloquear; con poco personal, el aprobador es otra jefatura o la gerencia según `umbral_aprobacion_pen` |
| P09 | Decision Record sin evidencia o sin responsable (ruta estándar y completa) | Bloqueo | No pasa a aprobación |
| P10 | Cotización solo `declarado` o provisional en un cierre | Bloqueo | Exigir ratificación escrita antes de aprobar |
| P11 | Cambio sensible (banco, RUC, contacto) por WhatsApp, llamada o papel | Bloqueo | No se acepta hasta verificarlo por canal alterno, por otra persona |
| P12 | Conflicto de cifras entre canales | Alerta | Mostrar la discrepancia; no elegir |
| P13 | Paquete con materiales de estrategias distintas, o material sin clasificar | Bloqueo | Reclasificar o dividir (trigger SQL) |
| P14 | Compra que excede el crédito disponible del proveedor (`v_credito_disponible`) | Bloqueo | Aprobación de finanzas o renegociar línea o plazo |
| P15 | Consumo real fuera de la banda del acuerdo marco, o demanda distinta del plan vigente | Alerta | Revisar el acuerdo y abrir nueva versión de `plan_demanda` |
| P16 | Material especificado sin merma validada, sin unidad de empaque o sin etapas de procura | Bloqueo | No pasa a RFQ |
| P17 | Fecha límite de decisión vencida o con holgura menor que `holgura_minima_dias` | Alerta | Ruta crítica al CPO y a Planning |
| P18 | Material especificado o a medida sin tarjeta kanban verificada por una persona | Bloqueo | No sale a obra ni se cierra la recepción |
| P19 | Equivalencia o sustitución de un material especificado sin aprobación del proyectista | Bloqueo | `NO_HOMOLOGADA`; pedir aprobación documentada |
| P20 | Oferta de subasta anormalmente baja, ofertas idénticas o patrón sospechoso | Alerta | Exigir sustento o muestras; alerta de compliance |
| P21 | Subasta sin invitados homologados, sin reglas aprobadas o sin precio de referencia | Bloqueo | No se inicia |
| P22 | Uso proyectado de la línea mayor que lo aprobado (`EXCEDIDA`) o sobre el umbral de riesgo (`RIESGO`), incluidos los proyectos `PROPUESTO` | Alerta | A finanzas y logística con mes, monto, proyecto y incremento; un `PROPUESTO` no pasa a `COMPROMETIDO` sin decisión de finanzas |
| P23 | Línea sin corte de más de 30 días, flujo sin actualizar, o proveedor o moneda sin línea registrada | Alerta | Proyección no confiable; pedir la línea o la actualización a finanzas; no asumir crédito ilimitado |
| P24 | (Fusionada en P23) | — | — |
| P25 | Subasta que pasa de `APROBADA` sin conductor o sin kit de conducción | Bloqueo | Completar el kit y asignar conductor (CHECK SQL) |
| P26 | BOM con ítems de procura incompletos (cantidad, fecha requerida, merma si el catálogo no la tiene, ritmo de entrega) o con código ausente o fuera del catálogo `catalogo_materiales_estandar` | Bloqueo | No se valida la versión (`v_bom_pendientes`); una persona aprueba el alta de un código nuevo |
| P27 | (Fusionada en P26) | — | — |
| P28 | Nueva versión del BOM que cambia ítems ya paquetizados o con RFQ u OC | Alerta | Impacto a `planner-procura` y al CPO; nada enviado cambia sin aprobación |
| P29 | El BEP/IPR no define parámetros obligatorios del modelo (`v_bim_faltantes`) | Bloqueo | No se toma el BOM como base; pedido de ajuste al BEP/IPR |
| P30 | RFQ a un proveedor que no es invitado aprobado, o con el documento sin aprobar | Bloqueo | Bloquear el registro (trigger SQL) |
| P31 | Invitar a un paquete especificado a un proveedor sin autorización vigente de la marca | Bloqueo | Salvo `excepcion_motivo` escrito por quien decide |
| P32 | Paquete `directa` sin causal válida, sin quien decide, sin motivo escrito o, en las causales técnicas, sin documento | Bloqueo | Decide una persona con autoridad distinta de quien propone (CHECK SQL) |
| P33 | Adjudicación directa con más de un proveedor aprobado o con uno que no indicó la persona | Bloqueo | Un solo proveedor, sin panel (triggers SQL) |

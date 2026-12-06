# Reglas de política verificables (implementar como SQL/código; el LLM solo las consulta)

| ID | Regla | Acción |
|----|-------|--------|
| P01 | Precio unitario > mejor precio histórico comparable (mismo ítem, ventana de fecha, volumen ajustado) + umbral % | Proponer correo de negociación |
| P02 | Oferta omite ítems/especificaciones del TdR | Estado `NO_HOMOLOGADA`; consulta al proveedor |
| P03 | Condición ofertada peor que `condiciones_cerradas` vigentes con ese proveedor | Alertar y proponer ajuste |
| P04 | Recomendación basada solo en precio con diferencias relevantes en plazo/garantía/alcance | Bloquear; exigir CBA |
| P05 | Monto adjudicado > presupuesto del paquete | Análisis de brechas obligatorio |
| P06 | Compras al mismo proveedor/rubro en ventana corta que evitan un umbral de aprobación | Alerta de fraccionamiento |
| P07 | Proveedor con alerta de seguridad alta sin liberar | Excluir de comparativos |
| P08 | Mismo usuario/agente propone y aprueba | Bloquear |
| P09 | Decision Record incompleto (sin evidencia o sin responsable) | No pasa a aprobación |
| P10 | Cotización solo `declarado`/`provisional` en un cierre | Exigir ratificación escrita antes de aprobar |
| P11 | Cambio sensible (banco, RUC, contacto) por WhatsApp/llamada/físico | Alerta alta + verificación por canal alterno por otra persona |
| P12 | Conflicto de cifras entre canales | Mostrar discrepancia; no elegir automáticamente |
| P13 | Paquete con materiales de estrategias distintas, o material sin clasificar | Bloquear (trigger SQL `trg_paquete_homogeneo`); reclasificar o dividir |
| P14 | Compromiso de volumen o compra (B/D) que excede el crédito disponible del proveedor (`v_credito_disponible`) | Alerta; requiere aprobación de finanzas o renegociar línea/plazo |
| P15 | Consumo real fuera de la banda del acuerdo marco (`v_consumo_vs_acuerdo`) o demanda proyectada distinta del plan vigente | Proponer revisión del acuerdo y nueva versión de `plan_demanda` |
| P16 | Material `especificado_proyecto` sin factor de desperdicio validado, sin unidad de empaque o sin etapas de procura | No pasa a RFQ (la cantidad no es confiable) |
| P17 | Fecha límite de decisión (`v_procura_critica`) vencida o con holgura menor al umbral | Alerta de ruta crítica al CPO y a Planning |
| P18 | Material `especificado_proyecto` o `a_medida` sin tarjeta kanban verificada por una persona | No se libera a obra ni se cierra la recepción |
| P19 | Equivalencia o sustitución de un material especificado sin aprobación del proyectista (`equivalencias_aprobadas`) | `NO_HOMOLOGADA`; solicitar aprobación documentada |
| P20 | Oferta de subasta anormalmente baja vs. histórico (umbral configurable), ofertas idénticas o patrón sospechoso | Exigir sustento o muestras; alerta de compliance |
| P21 | Subasta sin invitados homologados, sin reglas aprobadas o sin precio de referencia | No se inicia; permanece en `PREPARACION` |
| P22 | Utilizado proyectado de la línea de crédito de un proveedor excede lo aprobado en algún mes (`v_alertas_credito`, nivel `EXCEDIDA`), o supera el umbral de riesgo (nivel `RIESGO`), incluyendo proyectos en evaluación (`PROPUESTO`) | Alerta a finanzas y logística con mes de superación, monto y proyecto detonante; proponer incremento (`incremento_minimo` / `incremento_recomendado`) o reprogramar entregas/plazos. Un proyecto `PROPUESTO` no pasa a `COMPROMETIDO` sin decisión de finanzas |
| P23 | Línea de crédito sin corte reciente (más de 30 días) o flujo mensual sin actualizar | La proyección se marca no confiable; pedir actualización a finanzas antes de usarla en una negociación o en un cierre |
| P24 | Compra o compromiso (B/D) con un proveedor sin línea de crédito registrada, o en moneda sin línea | Pedir la línea a finanzas; no asumir crédito ilimitado |
| P25 | Subasta que pasa de `APROBADA` sin conductor asignado o sin kit de conducción preparado | Bloquear (CHECK SQL); completar el kit y asignar conductor |
| P26 | BOM con ítems de procura incompletos (sin unidad, cantidad, merma y su origen, partida del cronograma o modalidad de entrega; ítems periódicos sin ritmo; ítems que no van a procura sin responsable) | No se valida la versión (trigger SQL `trg_bom_validar`, `v_bom_pendientes`); se devuelve al equipo BIM |
| P27 | Código MasterFormat ausente o no incluido en `catalogo_materiales_estandar` | El ítem queda pendiente; la persona aprueba el alta del código o corrige |
| P28 | Nueva versión del BOM que cambia cantidad, cronograma, especificación o canal de ítems ya paquetizados o con RFQ/OC (`v_bom_cambios.en_procura`) | Alerta con el impacto a `planner-procura` y al CPO; nada ya enviado cambia sin aprobación humana |
| P29 | El BEP/IPR no define parámetros obligatorios del modelo (`v_bim_faltantes`) | No se toma el BOM como base de procura; se emite el pedido de ajuste al BEP/IPR (`templates/requisitos-parametros-bim.md`) |
| P30 | RFQ o envío a un proveedor que no es invitado aprobado del paquete, o con el documento (TdR/ficha/RFQ) sin aprobar | Bloquear el registro (trigger SQL `trg_rfq_requiere_invitado`); no se crean borradores sin invitados aprobados |
| P31 | Invitar, a un paquete `especificado_proyecto`, a un proveedor sin autorización vigente de la marca (riesgo de garantía) | Bloquear la aprobación salvo `excepcion_motivo` escrito por la persona que decide |
| P32 | Paquete en modalidad `directa` sin una causal válida (equipo o sistema específico, marca especificada, codiseñado con el proveedor, directorio o gerencia), sin quién decide, sin motivo escrito o, en las causales técnicas, sin documento | Bloquear (CHECK SQL); la decisión la toma una persona con autoridad, distinta de quien propone |
| P33 | Adjudicación directa con más de un proveedor aprobado, o con un proveedor que no indicó la persona | Bloquear (triggers SQL); la directa es un solo proveedor, sin panel de candidatos ni alternativas del agente |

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

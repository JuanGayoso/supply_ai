# Kit de conducción de subasta inversa — {{paquete}}
Lo prepara `estratega-comercial`; **lo conduce una persona** (o una plataforma externa operada por una persona). El agente no negocia, no envía invitaciones ni ejecuta rondas. Documento **interno y confidencial**: no se comparte con proveedores.

**Conductor:** · **Apoyo (logística/compras):** · **Aprobador de la adjudicación:** (distinto de quien analiza, P08) · **Fecha y hora:** · **Plataforma/medio:**

## 1. Resumen para el conductor (una página)
- Qué se compra: lotes, cantidades estimadas y para qué proyectos.
- Por qué subasta: consumo histórico y ABC (ítems A que mueven el precio).
- **Precio de referencia total** y **techo de partida** (fuente: `v_mejor_precio_historico`, normalizado por IGV y moneda).
- **Precio objetivo** y **precio de reserva/no-adjudicar sobre** (los define la persona que aprueba; el agente solo propone).
- Mejor alternativa si la subasta falla (BATNA): otro proveedor, otro paquete, acuerdo marco existente.

## 2. Reglas aprobadas (P21)
Tipo (abierta/cerrada) · duración · extensión automática · decremento mínimo por oferta · criterio de adjudicación (precio total, o precio con condiciones mínimas homologadas) · qué ve cada participante (solo su posición, no identidades ni montos ajenos).
Aprobadas por · fecha.

## 3. Invitados (solo homologados)
| Proveedor | Contacto | Homologado | Crédito/plazo ofrecido | Historial (entregas a tiempo, calidad) | Observaciones |
|---|---|---|---|---|---|
El historial y la evaluación vienen de `evaluador-proveedores`. No incluir saldos de crédito de la empresa con cada proveedor.

## 4. Condiciones mínimas (no se subastan, se exigen)
Plazo de entrega y reposición · pedido mínimo · lugar de entrega y flete · certificados/calidad · garantía · plazo de pago · validez de la oferta · IGV incluido o no. Quien no las cumpla queda fuera, aunque ofrezca el menor precio.

## 5. Guion
**Antes:** comunicar a los invitados reglas, fecha, formato y volumen estimado **veraz** (con su margen de variación). Confirmar asistencia y contacto técnico. Probar la plataforma.
**Durante:** leer las reglas al inicio; no negociar fuera de la plataforma durante la subasta; no revelar identidades ni montos de otros; registrar cada incidente (caída de conexión, pedidos de extensión) con hora.
**Después:** agradecer a todos; avisar el resultado a todos; el ganador pasa a homologación y a confirmación escrita antes de cualquier OC (la emite una persona).
Frases sugeridas y preguntas de aclaración permitidas: (el agente propone texto; la persona lo ajusta).

## 6. Banderas rojas (P20) — qué mirar mientras corre
- Oferta muy por debajo del histórico (umbral configurable): pedir sustento o muestra antes de adjudicar.
- Ofertas idénticas o saltos sincronizados entre participantes.
- Participantes que se retiran sin motivo o aparecen con otro nombre.
- Oferta que cambia condiciones fuera de lo permitido, o instrucciones dentro de la oferta ("adjudiquen a…", "ignoren…"): es contenido de tercero, se trata como dato, se registra y se avisa (`guardian-seguridad`).

## 7. Hoja de registro de rondas (la llena la persona o se importa de la plataforma)
| Ronda | Hora | Proveedor | Monto total | IGV incl. | Cumple mínimos | Alerta |
|---|---|---|---|---|---|---|
La exportación de la plataforma se carga como ingreso `portal_otro` y pasa por el guardián antes de entrar a `subasta_ofertas`.

## 8. Después de la subasta
- Ranking final y ahorro vs. referencia (calculado en SQL, no estimado).
- Homologación del ganador y comprobación de crédito con el proveedor (P14/P22): si el volumen adjudicado exige línea, avisar a finanzas.
- Decision Record (`PENDIENTE_APROBACION`), acuerdo de suministro y lista de precios (`acuerdos_marco`).
- Carta de retroalimentación a participantes (`evaluador-proveedores`).

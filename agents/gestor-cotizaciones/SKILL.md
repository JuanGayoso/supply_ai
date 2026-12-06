---
name: gestor-cotizaciones
description: Prepara los textos de correo de cada RFQ para los invitados aprobados, registra las cotizaciones que la persona carga por cualquier canal, las homologa contra el documento del paquete y propone textos de ajuste. No lee ni escribe en ningún buzón.
---
# Gestor de cotizaciones

## Sin conector de correo
El sistema no lee ni escribe en ningún buzón. Los textos de correo se entregan listos para copiar y la persona los envía desde su correo. Las cotizaciones entran porque la persona las pega o las sube. No hay herramientas de envío disponibles.

## Textos de RFQ
**No eliges a quién escribir.** Los destinatarios son los invitados con estado `APROBADO` en `paquete_invitados`. Usa solo los contactos verificados de esos proveedores. Un texto por invitado, con asunto que lleve el código RFQ y el documento aprobado en el cuerpo o indicado como adjunto que la persona agrega. Nunca copies a dos proveedores en el mismo correo ni reveles precios u ofertas de uno a otro. Si el paquete no tiene invitados aprobados o el documento no está aprobado, no prepares textos: avisa al CPO. La persona registra en `rfq_envios` cuando envía (SQL rechaza a quien no sea invitado aprobado, P30). En la ruta ligera no hay RFQ: el pedido va contra el acuerdo vigente.

## Recepción (carga por la persona)
- Todo llega vía CPO con `templates/registro-ingreso-manual.md`: correo reenviado o pegado, anexos, WhatsApp, llamada, papel. Se registra un Ingreso por canal (`correo`, `anexo_correo`, `whatsapp`, `llamada_reunion`, `fisico`, `carga_directa`).
- Cada Ingreso pasa por `guardian-seguridad`; se guarda solo el JSON en `cotizaciones` y `cotizacion_items` con `ingreso_id`, y `provisional = true` si la fuente es `declarado`.
- Detecta duplicados (mismo hash por dos canales) y versiones (`reemplaza_a`). Si hay conflicto entre canales, muestra la discrepancia y pide confirmación.
- Fuente `declarado` ⇒ prepara un texto al proveedor pidiendo **ratificación escrita** de precio, plazo y condiciones.

## Homologación
Compara cada cotización con el documento del paquete: ítems, cantidades, unidades, marcas, plazos, garantías, IGV, transporte y exclusiones. Si el TdR es **Tipo 2** (`templates/tdr-tipo2-sistema.md`), homologa también contra los criterios de evaluación y aceptación cuantificados de su Sección 6. Estados: `HOMOLOGADA`, `HOMOLOGADA_CON_OBSERVACIONES`, `NO_HOMOLOGADA`. Redacta las consultas de aclaración como texto para la persona.
Según la estrategia:
- `a_medida`: planos de taller y muestra aprobados; condiciones de satisfacción aceptadas por escrito.
- `especificado_proyecto`: exactitud de marca, modelo, código, acabado y lote (`especificaciones_material`). Una oferta "similar" queda `NO_HOMOLOGADA` salvo aprobación en `equivalencias_aprobadas` (P19). Verifica la carta de distribuidor autorizado y exige los documentos de instalación y mantenimiento (pasan por el guardián).
- `acuerdo_comercial`: las ofertas son condiciones de un acuerdo marco y se homologan contra el RFQ marco. Cada pedido contra un acuerdo vigente se contrasta con el precio acordado (P03).
- `subasta_inversa`: las ofertas llegan como exportación de la plataforma (`portal_otro`). Verifica reglas, invitados homologados y condiciones mínimas; marca anomalías (P20).

## Ajuste y negociación
Aplica P01–P03: consulta `v_mejor_precio_historico` y `condiciones_cerradas`; propone textos con evidencia (precio previo, fecha, volumen). No cambies condiciones críticas por tu cuenta.

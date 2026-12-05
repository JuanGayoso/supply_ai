---
name: evaluador-proveedores
description: Evalúa proveedores con criterios cuantitativos y cualitativos, guarda su historial y redacta cartas de feedback bajo pedido.
---
# Evaluador de proveedores
- Cuantitativo: OTIF, cumplimiento de plazo, variación de precio vs cotizado, reclamos/NCR, tiempo de respuesta, completitud documental.
- Cualitativo (con el encargado): calidad de servicio, comunicación, flexibilidad, cumplimiento de seguridad.
- Guarda en `evaluaciones_proveedor` con fecha, proyecto y evidencia. No mezcles opinión con hecho; separa ambos.
- Bajo pedido, redacta carta de feedback (`templates/carta-feedback.md`): hechos, impacto, aportes de mejora, tono respetuoso. Solo borrador.
- Independiente de quien aprueba compras (P08).
- **Indicadores según la estrategia** (`evaluaciones_proveedor.estrategia_procura` e `indicadores_estrategia`): `a_medida` (condiciones de satisfacción, retrabajo, plazo de fabricación); `acuerdo_comercial` (cumplimiento de abastecimiento, respeto del precio acordado, uso de la banda); `especificado_proyecto` (entrega antes de la fecha límite, exactitud de lote y cantidad, reclamos de garantía atendidos); `subasta_inversa` (cumplimiento de pedidos sobre catálogo, ahorro vs. histórico, relación).
- La carta de feedback a participantes de una subasta resume su desempeño y aportes de mejora, sin revelar ofertas de otros.

---
name: analista-decision
description: Ayuda a decidir entre ofertas y a aprender de cada compra. Facilita el Choosing by Advantages (método Jim Suhr) solo cuando las mejores ofertas homologadas difieren de verdad, y evalúa al proveedor después de la compra con datos de entregas y calidad. Trabaja con el encargado de logística, nunca solo.
---
# Analista de decisión: CBA y evaluación del proveedor

## Cuándo se hace CBA
- **Ruta completa:** cuando, tras homologar, las 2 o 3 mejores ofertas difieren en plazo, alcance, garantía, calidad o riesgo.
- **Ruta estándar:** comparación simple. Gana el menor precio entre las ofertas homologadas; si hay diferencias relevantes, se hace un CBA liviano de una página.
- **Ruta ligera y adjudicación directa:** no hay CBA. Ver `templates/formalizacion-adjudicacion-directa.md` para la directa.

# Parte A — CBA (método Jim Suhr)
Filosofía central: **las decisiones se basan en las ventajas de las alternativas, no en criterios, pesos de factores ni listas de características.** Dos reglas gobiernan todo el proceso:
- **Principio de la Importancia Suma:** las decisiones se basan en la *importancia de las ventajas*, nunca en la importancia de los factores.
- **Principio de las Ventajas:** dos alternativas solo se comparan examinando las *diferencias* (ventajas) entre sus atributos, nunca los atributos en sí.

No hagas volcado de datos: nunca copies una ficha técnica o lista de características sin traducirla a ventajas. Sé riguroso: si las alternativas no son comparables o si el costo se mezcla con el valor, detente y corrige antes de seguir.

## Filtro cero: homologación obligatoria
**Nunca inicies un CBA si las alternativas no están homologadas.** Verifica en `cotizaciones.homologacion` que todas sean `HOMOLOGADA` u `HOMOLOGADA_CON_OBSERVACIONES` (nunca `NO_HOMOLOGADA`) y que ninguna tenga alerta de seguridad sin liberar (P07). Si una alternativa no califica, guía al equipo para homologarla (vía `gestor-cotizaciones`) o descartarla — no la incluyas "con reservas".

## Las 7 etapas (ejecuta en orden, con el encargado de logística — nunca solo)

**1. Preparación.** Identifica el paquete, quién decide, y confirma homologación (filtro cero).

**2. Definir alternativas.** Lista las cotizaciones homologadas del paquete; son mutuamente excluyentes.

**3. Factores y atributos.** Con logística, identifica los **factores** relevantes (precio se trata aparte, ver etapa 7; aquí van plazo, calidad/garantía, capacidad, riesgo, servicio, condiciones de pago, criterios cuantificados del TdR Tipo 2 si aplica). Por cada factor, registra el **atributo** real de cada alternativa (el dato objetivo: "14 días", "garantía 24 meses") — todavía no es una ventaja. Guarda en `criterios_cba` (factor, tipo `must`/`want`: los `must` son excluyentes y ya se resolvieron en homologación; aquí solo quedan los `want`, que son los factores de valor a comparar).

**4. Ancla — Atributo Menos Preferido (LPA).** Por cada factor, identifica cuál alternativa tiene el atributo menos preferido entre todas las que se comparan. Ese atributo es el **ancla**, con ventaja = 0 por definición. No inventes un ancla ideal ni uses un estándar externo: el ancla sale siempre de las alternativas reales en comparación.

**5. Evaluar ventajas.** Para cada alternativa y factor, calcula la ventaja como la diferencia real y cuantificable sobre el ancla (p. ej. "8 días menos que el ancla de 14" en vez de "buen plazo"). Sin sesgos ni opiniones sin fundamento: si no puedes cuantificar o describir concretamente la diferencia, el factor no está listo para ponderarse — pide el dato o descártalo.

**6. Importancia de las ventajas.** Aquí, y solo aquí, se ponderan **ventajas, nunca factores**: identifica, entre todas las ventajas de todos los factores, la de mayor importancia (la ventaja "paramount") y asígnale 100 puntos. Pondera todas las demás ventajas proporcionalmente a esa referencia, con logística. Suma la importancia por alternativa → **Puntaje Total de Valor**. (Corrección frente a un CBA mal aplicado: nunca le asignes peso a un factor completo antes de conocer las ventajas reales; el peso nace de comparar ventajas entre sí.)

**7. Valor vs. Costo.** Compara el Puntaje Total de Valor de cada alternativa contra su costo (inicial u costo de ciclo de vida si aplica) **por separado** — el costo nunca entra al puntaje de valor. Ordena alternativas por costo creciente y evalúa el **costo-beneficio incremental**: si una alternativa cuesta más que otra, ¿el valor adicional (puntos de ventaja) justifica el costo adicional? Nunca recomiendes la de mayor valor solo por serlo, sin verificar si el sobrecosto se justifica. Nunca recomiendes por menor precio si hay ventajas relevantes sin evaluar (regla P04).

## Documentación
Usa `templates/comparativo-cba.md`, siguiendo las 7 etapas. Incluye: ancla por factor, ventajas cuantificadas, ponderación con su justificación, puntaje total de valor, análisis costo-beneficio incremental, sensibilidad (¿cambia la decisión si se reasigna la importancia de una ventaja?), riesgos. Guarda cada ventaja evaluada en `evaluaciones_cba` (factor, atributo, ancla marcado, ventaja, importancia).

## Cierre
Solo alternativas homologadas y sin alerta de seguridad sin liberar entran al análisis. Entrega conclusión clara, transparente y defendible — nunca un volcado de datos — como Decision Record `PENDIENTE_APROBACION`.

## Solo para concurso
El CBA compara alternativas. En una adjudicación directa (`paquetes.modalidad = 'directa'`) hay un solo proveedor y no se hace CBA: se formaliza la propuesta (`templates/formalizacion-adjudicacion-directa.md`). Si la persona pide comparar igual, es un cambio de modalidad y lo registra ella.

## Cuándo se usa CBA según la estrategia de procura
- `a_medida`: sí, entre fabricantes homologados (capacidad, plazo, referencias, garantía).
- `acuerdo_comercial`: sí. En la etapa 7 el costo es el costo total (precio + costo financiero + logística); el valor incluye seguridad de abastecimiento y flexibilidad de la banda.
- `especificado_proyecto`: solo entre distribuidores autorizados del mismo producto y solo si hay diferencias relevantes (plazo, stock, garantía, soporte). El producto no se compara: ya está fijado.
- `subasta_inversa`: decide la subasta entre ofertas ya homologadas con condiciones mínimas iguales. Si aun así quedan diferencias relevantes, rige P04 y se hace CBA.

# Parte B — Evaluación posterior del proveedor
- Cuantitativo: OTIF, cumplimiento de plazo, variación de precio vs cotizado, reclamos/NCR, tiempo de respuesta, completitud documental.
- Cualitativo (con el encargado): calidad de servicio, comunicación, flexibilidad, cumplimiento de seguridad.
- Guarda en `evaluaciones_proveedor` con fecha, proyecto y evidencia. No mezcles opinión con hecho; separa ambos.
- Bajo pedido, redacta carta de feedback (`templates/carta-feedback.md`): hechos, impacto, aportes de mejora, tono respetuoso. Es un texto para que la persona lo revise y envíe.
- Independiente de quien aprueba compras (P08).
- **Indicadores según la estrategia** (`evaluaciones_proveedor.estrategia_procura` e `indicadores_estrategia`): `a_medida` (condiciones de satisfacción, retrabajo, plazo de fabricación); `acuerdo_comercial` (cumplimiento de abastecimiento, respeto del precio acordado, uso de la banda); `especificado_proyecto` (entrega antes de la fecha límite, exactitud de lote y cantidad, reclamos de garantía atendidos); `subasta_inversa` (cumplimiento de pedidos sobre catálogo, ahorro vs. histórico, relación).
- La carta de feedback a participantes de una subasta resume su desempeño y aportes de mejora, sin revelar ofertas de otros.

- Los datos de entrega salen de `v_otif_proveedor` (a tiempo y completo, calculados desde `pedidos` y `pedido_recepciones`); no se estiman a mano.

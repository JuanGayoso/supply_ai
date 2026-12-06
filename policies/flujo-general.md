# Flujo general de Supply AI
Del modelo BIM a la compra cerrada, con lo mínimo que protege a la obra. Cada etapa tiene un responsable, un resultado y una puerta. El estado de cada paquete está en `v_estado_paquetes`.

## Tres rutas según valor y criticidad
No todo se compra igual. `planner-procura` propone la ruta con `v_ruta_sugerida` y logística la confirma.

| Ruta | Cuándo | Qué incluye | Qué no incluye |
|---|---|---|---|
| Ligera | Pedido contra un acuerdo marco o una subasta vigente (`paquetes.acuerdo_marco_id`) | Pedido, seguimiento y recepción | TdR, RFQ, CBA y Decision Record: la OC es el registro |
| Estándar | Concurso con 2 o 3 invitados preaprobados | Homologación y comparación simple: gana el menor precio homologado; CBA liviano de una página si difieren plazo, garantía o alcance | Kanban, CBA completo |
| Completa | Especificado, a medida, adjudicación directa, monto sobre el umbral o ruta crítica | CBA cuando las mejores ofertas difieren, Decision Record, kanban (especificado y a medida), formalización (directa) | — |

Los umbrales de monto y la holgura mínima los fija la empresa en `parametros_politica`; lo que falta se ve en `v_parametros_pendientes`.

## Seis etapas
| # | Etapa | Agente | Decide la persona | Resultado | Puerta |
|---|---|---|---|---|---|
| 1 | Pedido desde el BIM | `coordinador-bim-logistico` | Equipo BIM y logística (valida cada versión) | BOM vigente con cinco datos mínimos por ítem; el resto sale del catálogo | P26, P29 |
| 2 | Paquetes y calendario | `planner-procura` | Logística valida | Estrategia por defecto con excepciones revisadas, paquetes de una estrategia, ruta, modalidad, calendario y control de presupuesto | P13, P16, P17, P05 |
| 3 | Invitados y documento | `planner-procura` (invitados), `redactor-documentos` (documento) | **Logística aprueba invitados y documento en un solo acto** | Preaprobados aplicados; invitados y documento aprobados | P30, P31, P07, P32, P33 |
| 4 | Cotizar y comparar | `gestor-cotizaciones`, `guardian-seguridad`, `analista-decision` | Logística fija las ventajas del CBA (ruta completa) | Textos de correo listos para copiar, ofertas homologadas y comparación | P01–P03, P10–P12, P19 |
| 5 | Decidir | CPO | **Aprueba una persona distinta de quien propone** | Decision Record según la ruta; OC emitida por la persona y registrada en `pedidos` | P04, P08, P09, P14 |
| 6 | Seguimiento | `analista-decision`, CPO | Logística | Look-ahead semanal, pedidos atrasados, recepción con evidencia, OTIF y evaluación | P15, P17, P18, P22 |

Las etapas 3 y 4 pueden solaparse: el RFQ sale cuando invitados y documento están aprobados. En una adjudicación directa, la etapa 4 es una formalización de la propuesta y no un concurso (`templates/formalizacion-adjudicacion-directa.md`).

## Look-ahead semanal
Cada semana, en la reunión de planificación de obra, se revisa `v_lookahead_materiales`: el material que la obra necesita en las próximas 6 semanas y en qué va (sin pedido, en camino, atrasado, recibido). Es la forma de liberar la restricción de material antes de que detenga la obra.

## Seguimiento del pedido emitido
La OC se emite fuera del sistema. La persona registra en `pedidos` el número de OC, la fecha prometida y la cantidad, y en `pedido_recepciones` cada recepción con su evidencia. `v_pedidos_estado` marca atrasos y promesas posteriores a la fecha en obra; `v_otif_proveedor` mide entregas completas y a tiempo.

## Reprogramación o cambio de diseño
Llega como nueva versión del BOM (etapa 1). `v_bom_cambios` muestra qué cambió y qué ya está en procura (P28). Nada enviado cambia sin aprobación.

## Una fuente de verdad por dato
Las personas llenan los libros compartidos (crédito, directorio) y los datos fluyen en un solo sentido hacia la base. Los agentes solo escriben en las pestañas de alertas y de registro de esos libros.

## Piloto antes de ampliar
Se prueba con un proyecto antes de construir más. Se miden los días de ciclo por paquete, el porcentaje de paquetes por ruta, los pedidos atrasados y las veces que un bloqueo detuvo una compra legítima.

## Expediente logístico del proyecto
El BOM vigente y sus versiones, los paquetes con estrategia y calendario, los invitados, los documentos aprobados, los RFQ enviados, las cotizaciones, los pedidos y los Decision Record. Se consulta por paquete en `v_estado_paquetes`.

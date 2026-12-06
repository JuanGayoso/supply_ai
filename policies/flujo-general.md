# Flujo general de Supply AI
Del modelo BIM a la compra cerrada. Cada etapa tiene un responsable, un resultado y una puerta que debe cumplirse antes de pasar a la siguiente. El estado de cada paquete se ve en `v_estado_paquetes`.

| # | Etapa | Agente | Decide la persona | Resultado | Puerta |
|---|---|---|---|---|---|
| 0 | Requisitos del modelo | `coordinador-bim-logistico` | Equipo BIM y logística | BEP/IPR con los parámetros de logística | P29 |
| 1 | BOM y expediente logístico | `coordinador-bim-logistico` | Logística valida cada versión | BOM vigente: código estándar, merma, canal, empaque, cronograma | P26, P27 |
| 2 | Estrategia y paquetes | `planner-procura` | Logística valida | Materiales clasificados (a medida, acuerdo comercial, especificado, subasta), paquetes de una sola estrategia, calendario de lanzamiento | P13, P16, P17 |
| 3 | Selección de proveedores | `analista-sourcing` (con `analista-credito`) | **Logística decide la lista de invitados** | `paquete_invitados` aprobados por paquete | P30, P31, P07 |
| 4 | Documento del paquete | `redactor-tdr` o `estratega-comercial` | Quien corresponda aprueba | TdR, ficha, RFQ marco o reglas de subasta aprobados | P18, P19, P21 |
| 5 | Borradores de RFQ | `gestor-cotizaciones` | Una persona envía | Un borrador por invitado aprobado; envío registrado en `rfq_envios` | P30 |
| 6 | Recepción de cotizaciones | `gestor-cotizaciones` y `guardian-seguridad` | — | Cotizaciones estructuradas, por cualquier canal, sin instrucciones de terceros | P11, P12 |
| 7 | Homologación y comparativo | `gestor-cotizaciones`, `analista-cba` | Logística fija pesos de las ventajas | Ofertas homologadas y comparativo CBA | P01–P03, P10 |
| 8 | Cierre | CPO, `analista-credito` | **Aprueba una persona distinta de quien propone** | Brecha contra presupuesto, efecto en la línea de crédito, cronograma de entregas, Decision Record | P08, P14, P22 |
| 9 | Seguimiento y evaluación | `estratega-comercial`, `evaluador-proveedores` | Logística | Consumo contra acuerdos, recepción con kanban, evaluación del proveedor | P15, P17, P18 |

Las etapas 3 y 4 pueden avanzar en paralelo. El RFQ se arma cuando ambas están aprobadas.

## Reprogramación o cambio de diseño
Llega como una nueva versión del BOM (etapa 1). `v_bom_cambios` muestra qué cambió y qué ya está en procura (P28). `planner-procura` propone ajustes; nada enviado cambia sin aprobación.

## Qué es el expediente logístico del proyecto
El BOM vigente con sus versiones, los paquetes con su estrategia y calendario, las listas de invitados, los documentos aprobados, los RFQ enviados, las cotizaciones y los Decision Record. Se consulta por paquete en `v_estado_paquetes`.

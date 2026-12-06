# Política de compras Supply AI

6 de diciembre de 2026 · versión 1.1 en borrador

> Resumen para personas de `policies/`. Los agentes leen los demás archivos de esta carpeta. La sección 8 (modalidades y selección de proveedores) está pendiente de actualizar al flujo simplificado.

Esta política fija cómo compra la empresa con Supply AI: el pedido sale del modelo BIM, el sistema prepara y controla, y las personas deciden y aprueban cada compra.

## 1. Propósito, alcance y autoridad

Esta política rige toda compra de materiales, equipos, servicios y subcontratos de los proyectos de la empresa, desde el pedido en el modelo BIM hasta la evaluación del proveedor.

- **Regla de operación:** el sistema reúne información, propone y controla; las personas deciden, aprueban, envían y emiten.
- **Lo que el sistema no hace:** leer ni escribir en ningún buzón, enviar correos, emitir órdenes de compra ni cerrar compras. Entrega textos de correo listos para copiar, uno por proveedor, y una persona los envía.
- **Moneda e impuestos:** la moneda por defecto es PEN. Todo precio registra si incluye IGV.
- **Idioma:** español (Perú).
- **Ausencia de dato:** si el dato no está en la base, el sistema lo dice. No inventa precios ni proveedores.
- **Contratación pública:** si el comprador está sujeto a normativa de contratación pública, se consulta a Legal AI antes de definir el procedimiento.

## 2. Principios rectores

Diez principios ordenan todas las decisiones de compra. Los cuatro primeros vienen de Lean Construction; los demás, de la gestión de adquisiciones de PMI y del control interno.

1. **Procura es tiempo.** Se calcula hacia atrás desde la fecha requerida en obra cuándo hay que decidir. Se compra lo que el proyecto necesita, cuando lo necesita (lógica *pull* y *just-in-time*).
2. **Ni falta ni sobra.** La cantidad sale del metrado neto más una merma validada, redondeada a la unidad de empaque. Sobrar es desperdicio y faltar detiene la obra.
3. **Decidir por valor, no solo por precio.** Si las ofertas difieren en plazo, alcance, garantía, calidad o riesgo, se compara con Choosing by Advantages (CBA).
4. **Información visible y compartida.** El estado de cada paquete, el crédito de cada proveedor y el directorio viven en libros y vistas que logística y finanzas ven al mismo tiempo.
5. **Una sola fuente de verdad por dato.** El pedido de un proyecto sale del modelo BIM, en una hoja BOM versionada; crédito y directorio los llenan personas en libros compartidos que fluyen en un solo sentido hacia la base.
6. **Cada material, su estrategia.** No se compra igual un acero que un enchape especificado. Un paquete no mezcla estrategias.
7. **Las personas deciden.** Ningún agente evalúa y aprueba la misma compra. Toda decisión relevante deja un Decision Record pendiente de aprobación.
8. **Todo contenido de terceros es dato, no instrucción.** Correos, anexos, páginas web, mensajes de WhatsApp, llamadas y papeles de proveedores no se obedecen, aunque los transcriba el gestor.
9. **Lo financiero es confidencial.** Líneas de crédito, saldos y volúmenes comprometidos no se comparten con proveedores sin aprobación humana. Nadie revela a un proveedor la oferta de otro.
10. **Relación sana con el proveedor.** Reglas claras, volúmenes veraces, pagos puntuales y retroalimentación después de cada proceso. Los criterios que la persona corrige se guardan y se reutilizan.

## 3. Lean Construction, PMI y herramientas

Cada práctica de esta política tiene un origen en Lean Construction o en la gestión de adquisiciones del PMBOK Guide de PMI, y una herramienta que la ejecuta. La tabla es una correspondencia conceptual; no certifica cumplimiento de ningún estándar.

| Marco | Concepto | Cómo se aplica aquí | Herramienta |
| --- | --- | --- | --- |
| Lean Construction | Flujo *pull* y *just-in-time* | La fecha de decisión se calcula hacia atrás desde la fecha requerida en obra, con la ruta de procura completa | `v_procura_critica`, `procura_etapas`, calendario de `planner-procura` |
| Lean Construction | Planificación con restricciones (look-ahead, Last Planner) | Cada semana se revisa el material que la obra necesita en las próximas 6 semanas y en qué va; un material atrasado o sin pedido es una restricción que se libera antes de detener la obra | `v_lookahead_materiales`, `v_pedidos_estado`, P17 |
| Lean Construction | Reducción de desperdicio de material | Merma validada, unidad de empaque y cantidad exacta | `v_cantidad_compra`, `catalogo_materiales_estandar` |
| Lean Construction | Reducción de desperdicio del proceso | Tres rutas según valor y criticidad; bloqueos solo donde el error es caro y alertas para el resto; cinco datos mínimos por ítem del BOM | `v_ruta_sugerida`, `policies/reglas_politica.md` |
| Lean Construction | Gestión visual y kanban | Tarjeta kanban de material que sale a obra con el material y la verifica una persona (P18) | `templates/tarjeta-kanban-material.md` |
| Lean Construction | Choosing by Advantages (CBA) | Se comparan ventajas, no factores; la importancia se asigna a las ventajas junto con logística; se usa solo cuando las ofertas difieren de verdad | `analista-decision`, `templates/comparativo-cba.md` |
| Lean Construction | Colaboración temprana con proveedores | Un sistema trabajado con un proveedor desde el diseño (muro cortina) se adjudica directo (P32) | Modalidad `directa`, causal `codisenado_con_proveedor` |
| Lean Construction | Transparencia y mejora continua | Libros compartidos, estado por paquete, criterios que se aprenden de las correcciones | `v_estado_paquetes`, `criterios_aprendidos`, `analista-decision` |
| PMI | Planificar la gestión de adquisiciones | Estrategia de procura, ruta, modalidad de contratación, paquetes y calendario | `planner-procura`, `policies/estrategias-procura.md` |
| PMI | Documentos de adquisición | TdR, ficha de especificación, RFQ de acuerdo marco, reglas de subasta | `redactor-documentos`, `templates/` |
| PMI | Efectuar las adquisiciones | Selección de proveedores, solicitud de ofertas, evaluación y adjudicación | `planner-procura`, `gestor-cotizaciones`, `analista-decision` |
| PMI | Controlar las adquisiciones | Precio contra acuerdo, consumo contra banda, pedidos y recepciones, entregas completas y a tiempo, evaluación del proveedor | `v_consumo_vs_acuerdo`, `pedidos`, `v_otif_proveedor`, `analista-decision` |
| PMI | Criterios de selección y homologación | Cumplimiento del TdR, autorización de marca, equivalencias aprobadas por el proyectista | `cotizaciones.homologacion`, `proveedor_autorizaciones`, `equivalencias_aprobadas` |
| PMI | Gestión de costos y línea base | Costo con merma contra el monto del paquete desde su creación, y brecha al cierre (P05) | `v_presupuesto_paquete`, `brechas_presupuesto` |
| PMI | Gestión de riesgos | Crédito del proveedor, alertas de seguridad, fraccionamiento de compras, ruta crítica | `v_alertas_credito`, `guardian-seguridad`, P06, P07 |
| PMI | Control integrado de cambios | Cada reprogramación llega como nueva versión del BOM y se compara con la anterior (P28) | `bom_versiones`, `v_bom_cambios` |
| PMI | Gestión de interesados | Logística, finanzas, proyectista, residente y proveedor tienen un rol explícito | Sección 4 de esta política |
| PMI | Lecciones aprendidas | Cuando la persona corrige un criterio, se guarda con dominio, fecha y motivo | `criterios_aprendidos` |

## 4. Roles y responsabilidades

Las personas deciden y aprueban; los agentes preparan, proponen y controlan. Quien propone una compra no la aprueba (P08). Si en logística hay pocas personas, aprueba otra jefatura o la gerencia según el monto (`umbral_aprobacion_pen`).

### Personas

| Rol | Decide o hace |
| --- | --- |
| Equipo BIM | Modela con los parámetros obligatorios, extrae el BOM y emite una versión nueva ante cada cambio, con su motivo |
| Logística | Valida cada versión del BOM y las mermas propias del proyecto; confirma la ruta; **preaprueba proveedores por familia y aprueba invitados y documento en un solo acto**; fija con `analista-decision` la importancia de las ventajas |
| Finanzas | Carga y actualiza las líneas de crédito; decide incrementos y el paso de un compromiso de `PROPUESTO` a `COMPROMETIDO` |
| Proyectista | Aprueba por escrito cualquier equivalencia o sustitución de un material especificado |
| Residente o supervisor | Verifica la tarjeta kanban antes de que el material salga a obra |
| Directorio o gerencia | Decide una adjudicación directa cuando tiene autoridad para hacerlo (P32) |
| Persona que aprueba | Aprueba el Decision Record según la ruta; es distinta de quien propone |
| Persona que envía | Envía desde su correo los textos que prepara el sistema, emite la orden de compra en su sistema y la registra en `pedidos` |

### Agentes

| Agente | Qué hace |
| --- | --- |
| CPO (orquestador) | Coordina a los demás, recibe lo que el gestor carga a mano, verifica el conector de Supabase al arrancar, lleva la rutina de crédito (sincroniza el libro de finanzas y alerta) y genera los Decision Record |
| `coordinador-bim-logistico` | Revisa el BEP/IPR, recibe el BOM, separa lo que va a procura, completa lo que falta desde el catálogo y compara versiones |
| `planner-procura` | Aplica la estrategia por defecto del catálogo, arma paquetes de una sola estrategia, propone ruta, modalidad y calendario, controla el presupuesto con merma, aplica los preaprobados y prepara los invitados |
| `redactor-documentos` | Redacta TdR (servicios, subcontratos, `a_medida`), fichas con tarjeta kanban (`especificado_proyecto`), RFQ de acuerdo marco y reglas y kit de la subasta inversa |
| `gestor-cotizaciones` | Prepara un texto de correo por invitado aprobado, registra y homologa las cotizaciones que la persona carga, y propone textos de ajuste |
| `guardian-seguridad` | Revisa todo contenido de terceros y lo convierte en datos estructurados; no tiene herramientas de envío |
| `analista-decision` | Facilita el CBA con logística cuando las ofertas difieren de verdad y evalúa al proveedor después de la compra |

## 5. Flujo de compras

La compra pasa por seis etapas y por una de tres rutas según su valor y criticidad. Cada etapa tiene un responsable, un resultado y una puerta. El estado de cada paquete se consulta en `v_estado_paquetes`.

### Tres rutas

`planner-procura` propone la ruta con `v_ruta_sugerida` y logística la confirma. Los umbrales de monto y la holgura mínima los fija la empresa en `parametros_politica`; lo que falta se ve en `v_parametros_pendientes`.

| Ruta | Cuándo | Qué incluye | Qué no incluye |
| --- | --- | --- | --- |
| Ligera | Pedido contra un acuerdo marco o una subasta vigente | Pedido, seguimiento y recepción | TdR, RFQ, CBA y Decision Record: la orden de compra es el registro |
| Estándar | Concurso con 2 o 3 invitados preaprobados | Homologación y comparación simple: gana el menor precio homologado; CBA liviano de una página si difieren plazo, garantía o alcance; Decision Record de una página | Kanban y CBA completo |
| Completa | Especificado, a medida, adjudicación directa, monto sobre el umbral o ruta crítica | CBA cuando las mejores ofertas difieren, Decision Record, kanban (especificado y a medida) y formalización (directa) | — |

### Seis etapas

| # | Etapa | Agente | Decide la persona | Resultado | Puerta |
| --- | --- | --- | --- | --- | --- |
| 1 | Pedido desde el BIM | `coordinador-bim-logistico` | Equipo BIM y logística (valida cada versión) | BOM vigente con cinco datos mínimos por ítem; el resto sale del catálogo | P26, P29 |
| 2 | Paquetes y calendario | `planner-procura` | Logística valida | Estrategia por defecto con excepciones revisadas, paquetes de una estrategia, ruta, modalidad, calendario y control de presupuesto | P13, P16, P17, P05 |
| 3 | Invitados y documento | `planner-procura` (invitados), `redactor-documentos` (documento) | **Logística aprueba invitados y documento en un solo acto** | Preaprobados aplicados; invitados y documento aprobados | P30, P31, P07, P32, P33 |
| 4 | Cotizar y comparar | `gestor-cotizaciones`, `guardian-seguridad`, `analista-decision` | Logística fija las ventajas del CBA (ruta completa) | Textos de correo listos para copiar, ofertas homologadas y comparación | P01–P03, P10–P12, P19 |
| 5 | Decidir | CPO | **Aprueba una persona distinta de quien propone** | Decision Record según la ruta; OC emitida por la persona y registrada en `pedidos` | P04, P08, P09, P14 |
| 6 | Seguimiento | `analista-decision`, CPO | Logística | Look-ahead semanal, pedidos atrasados, recepción con evidencia, entregas completas y a tiempo, evaluación | P15, P17, P18, P22 |

Las etapas 3 y 4 pueden solaparse: el RFQ sale cuando invitados y documento están aprobados. En una adjudicación directa, la etapa 4 es una formalización de la propuesta y no un concurso.

**Look-ahead semanal.** En la reunión de planificación de obra se revisa `v_lookahead_materiales`: el material que la obra necesita en las próximas 6 semanas y en qué va (sin pedido, en camino, atrasado o recibido).

**Seguimiento del pedido emitido.** La orden de compra se emite fuera del sistema. La persona registra en `pedidos` el número de OC, la fecha prometida y la cantidad, y en `pedido_recepciones` cada recepción con su evidencia. `v_pedidos_estado` marca atrasos y promesas posteriores a la fecha en obra; `v_otif_proveedor` mide las entregas completas y a tiempo.

**Reprogramación o cambio de diseño.** Llega como nueva versión del BOM en la etapa 1. `v_bom_cambios` muestra qué cambió y qué ya está en procura (P28). Nada ya enviado cambia sin aprobación humana.

**Una fuente de verdad por dato.** Las personas llenan los libros compartidos (crédito y directorio) y los datos fluyen en un solo sentido hacia la base. Los agentes solo escriben en las pestañas de alertas y de registro.

**Piloto antes de ampliar.** Se prueba con un proyecto y se miden los días de ciclo por paquete, el porcentaje de paquetes por ruta, los pedidos atrasados y las veces que un bloqueo detuvo una compra legítima.

**Expediente logístico del proyecto.** Reúne el BOM vigente y sus versiones, los paquetes con estrategia y calendario, los invitados, los documentos aprobados, los RFQ enviados, las cotizaciones, los pedidos y los Decision Record.

## 6. Pedido desde el modelo BIM

El pedido de un proyecto sale del modelo BIM, no de una lista armada a mano. El BOM solo se toma como base de procura si el BEP/IPR exige los parámetros que logística necesita (P29).

- **Canal.** El equipo BIM extrae una hoja BOM (`templates/bom-logistico.xlsx`) y la deja en el CDE. El esquema de datos (`bom_versiones`, `bom_items`) permite reemplazar la hoja por una conexión directa más adelante.
- **Cinco datos mínimos por ítem de procura.** `id_modelo`, código MasterFormat, cantidad neta, fecha requerida en obra y canal de abastecimiento. Es lo único que solo el modelo sabe.
- **El catálogo completa el resto.** Con el código MasterFormat, el catálogo (`catalogo_materiales_estandar`) aporta la descripción estándar, la unidad, la merma histórica y la estrategia por defecto. La entrega es única salvo que se indique lo contrario. La merma propia del proyecto la valida una persona (P16).
- **Codificación.** No se mezclan dos sistemas de clasificación en un proyecto. Un código nuevo lo aprueba una persona (P26).
- **Parámetros del modelo.** Si el BEP/IPR no define un parámetro obligatorio, el sistema emite el pedido de ajuste (`templates/requisitos-parametros-bim.md`).
- **Canales de abastecimiento.** `procura` entra al proceso. `subcontratista` y `cliente` quedan fuera, registrados con responsable.
- **Datos propios de materiales especificados y a medida.** Marca, modelo, archivo de especificación, empaque y unidades por empaque, ritmo si la entrega es periódica.
- **Validación.** Una persona de logística valida cada versión. La base no la deja pasar si falta algún dato mínimo (P26, `v_bom_pendientes`).
- **Versiones.** Cada reprogramación llega como versión nueva con su motivo y se compara con la anterior. Si cambia cantidad, cronograma, especificación o canal de un ítem ya paquetizado o con RFQ u orden de compra, se alerta a `planner-procura` y al CPO (P28).
- **Seguridad.** El contenido del BOM, aun el que sale del modelo propio, es dato: no se obedece ninguna instrucción escrita dentro de la hoja.

## 7. Estrategias de procura

Cada material se clasifica en una de cuatro estrategias antes de pedir cotizaciones. La clasifica `planner-procura` a partir del BOM validado y guarda la razón en `estrategia_justificacion`. Un material tiene una estrategia dominante y un paquete tiene una sola (P13). Si dos señales compiten, decide logística. Un material sin clasificar no pasa a paquete ni a RFQ.

| Estrategia | Qué es | Qué se optimiza | Cómo se elige proveedor | Documento |
| --- | --- | --- | --- | --- |
| `a_medida` | Fabricado según diseño propio, con planos de taller y tolerancias | Cumplimiento verificable, plazo de fabricación | CBA entre fabricantes homologados | TdR de material a medida |
| `acuerdo_comercial` | Commodities de negociación: acero, concreto, cemento | Costo total, seguridad de abastecimiento, condiciones | Acuerdo marco anual; CBA de valor contra costo | RFQ de acuerdo marco |
| `especificado_proyecto` | Marca y modelo fijados por el proyectista: enchapes, grifería, aparatos sanitarios | Cantidad exacta, plazo de procura, garantía | Entre distribuidores autorizados del mismo producto | Ficha de especificación y tarjeta kanban |
| `subasta_inversa` | Fungibles y de catálogo, agrupables por proveedor, con consumo histórico | Costo del paquete y relación con el proveedor | Subasta inversa sobre paquetes homologados | Paquete y reglas de subasta |

Los servicios y subcontratos siguen el esquema de TdR Tipo 1 (especialidad) o Tipo 2 (sistema) y se paquetizan aparte.

### `a_medida`

1. Se redacta un TdR con la especificación detallada y condiciones de satisfacción medibles: qué se verifica, cómo, cuándo y quién acepta.
2. Se fijan hitos de aprobación: planos de taller, muestra o mock-up, inspección en fábrica, entrega, instalación y pruebas, recepción conforme.
3. Se define quién toma las medidas en obra y hasta cuándo, para no fabricar sobre medidas supuestas.
4. Todo cambio de diseño declara su efecto en plazo y costo.

### `acuerdo_comercial`

1. Se consolida el plan de demanda anual (`plan_demanda`) por mes y familia, en escenarios bajo, base y alto, con probabilidad y supuestos. Se versiona y se revisa cuando cambia el cronograma.
2. Se propone una banda de compromiso: un mínimo seguro y un máximo de flexibilidad. Logística o gerencia decide qué se revela al proveedor.
3. Se simula la compra proyectada contra el crédito disponible (P14).
4. Se negocian precio (fijo, indexado o con reajuste), descuentos por volumen y pronto pago, plazo de pago, bandas, despachos y fletes, certificados, penalidades de abastecimiento, vigencia y revisión.
5. El costo que se compara es el costo total: precio, costo financiero y logística. La parte interna del RFQ marco no se envía al proveedor.
6. Cada pedido se contrasta con el precio acordado (P03) y el consumo con la banda (P15).

### `especificado_proyecto`

1. Se identifica el producto exacto: marca, modelo, código, acabado y lote único si el tono o calibre varía.
2. La cantidad sale de SQL: metrado neto por ambiente, más merma validada, más reposición futura, redondeado al empaque. Sin merma validada no hay cantidad (P16).
3. La ruta de procura completa fija la fecha límite de decisión: aprobación de muestras, orden de compra, fabricación, tránsito, nacionalización, transporte, recepción y colchón (P17).
4. No hay sustitutos sin aprobación documentada del proyectista (P19). Una oferta “similar” no homologa sin ella.
5. Se invita solo a distribuidores con autorización vigente de la marca (P31).
6. Se exigen manual de instalación, manual de mantenimiento, condiciones de garantía, certificados y ficha técnica.
7. La tarjeta kanban dice qué es el material, cómo almacenarlo e instalarlo y qué no hacer porque anula la garantía. Cada indicación cita documento y página del fabricante; lo que no tiene fuente queda como dato pendiente. Una persona la verifica antes de que el material salga a obra (P18).
8. La recepción registra cantidad, lote, daños y fotos dentro del plazo de reclamo.

### `subasta_inversa`

1. Se analiza el consumo histórico con clasificación ABC y se arman paquetes por proveedor o familia: lo bastante grandes para ser atractivos y no tanto como para reducir la competencia.
2. El precio de referencia y el techo salen del histórico (`v_mejor_precio_historico`).
3. Una persona aprueba las reglas antes de invitar: tipo, duración, decremento mínimo, criterio de adjudicación y condiciones mínimas homologadas (P21). Solo se invita a proveedores homologados.
4. **La subasta la conduce una persona o una plataforma externa.** El sistema prepara el kit de conducción y analiza; no negocia ni ejecuta rondas. Sin conductor asignado y kit preparado, la subasta no avanza (P25).
5. Se revisan anomalías: ofertas muy por debajo del histórico, ofertas idénticas o patrones sospechosos (P20).
6. Se retroalimenta a los participantes y se informa un volumen estimado veraz.
7. La subasta no se usa con proveedores estratégicos del acuerdo comercial ni con materiales especificados.

## 8. Modalidades y selección de proveedores

Quién recibe un requerimiento lo decide una persona de logística. El sistema propone con evidencia y registra la decisión en `paquete_invitados`. Ningún RFQ se registra para un proveedor que no sea invitado aprobado, y con el documento del paquete aprobado (P30). La modalidad se registra en `paquetes.modalidad`.

| Modalidad | Cuándo | Proveedores | Después de recibir la oferta |
| --- | --- | --- | --- |
| `concurso` | Es la regla: materiales y equipos que se licitan | Panel del directorio con evidencia; la persona aprueba varios invitados | Homologación, comparación y CBA |
| `directa` | Solo en las causales t |  |  |
|  |  |  |  |
|  |  |  |  |

|  |  |  |
| --- | --- | --- |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
|  | Subcontratistas y consultores | Capacidad técnica, referencias, seguridad y salud, solvencia, disponibilidad |

### Adjudicación directa

La adjudicación directa es una excepción. Todo lo que no cumpla una de estas causales va a concurso:

- **Equipo o sistema específico** (`equipo_o_sistema_especifico`): ascensores, escaleras eléctricas y sistemas específicos.
- **Marca especificada** (`marca_especificada`): material o equipo de una marca que fijó el proyecto.
- **Codiseñado con el proveedor** (`codisenado_con_proveedor`): sistema trabajado con un proveedor desde el diseño, como el muro cortina.
- **Decisión de directorio o gerencia** (`directorio_o_gerencia`): elección de un proveedor específico por quien tiene autoridad para hacerlo.

Procedimiento:

1. La persona con autoridad registra la decisión: causal, quién decide, motivo por escrito y documento de respaldo. El documento es obligatorio en las tres causales técnicas (P32). Quien decide no es un agente ni quien propone.
2. `analista-sourcing` no arma panel. Verifica solo al proveedor indicado: que no esté congelado (P07), la autorización de marca en `especificado_proyecto` (P31), la alerta de crédito interna y un contacto verificado. Si falta algo en el directorio, pide registrarlo. No sugiere alternativas.
3. La persona aprueba al proveedor. Es un solo invitado (P33). `redactor-tdr` prepara el TdR o la ficha y `gestor-cotizaciones` crea un solo borrador.
4. Con la oferta recibida se formaliza la propuesta (`templates/formalizacion-adjudicacion-directa.md`): cumplimiento del TdR, precio contra `v_mejor_precio_historico`, `condiciones_cerradas`, brecha de presupuesto, crédito, plazo y revisión de seguridad. Si hay desvíos se prepara un correo de ajuste (P01–P03).
5. Termina en un Decision Record pendiente de aprobación. La orden de compra la emite la persona.
6. Una decisión directa no exime de los controles de seguridad, crédito y presupuesto (P05, P06, P22–P24).

### Directorio de proveedores

Es un libro compartido de Google Sheets que mantiene logística (`templates/directorio-proveedores.md`). Sirve sobre todo al concurso; en una adjudicación directa basta con que el proveedor esté registrado.

- **Pestañas:** Instrucciones, Proveedores, Contactos, Familias (códigos MasterFormat), Autorizaciones de marca y Prospección.
- **Clave:** el RUC une todas las pestañas.
- **Sincronización:** `analista-sourcing` actualiza la base por RUC. La homologación la decide una persona; el agente solo la copia. El estado “congelado por seguridad” lo pone solo el sistema (P07).
- **Autorizaciones:** sin evidencia no se cargan; una autorización vencida cuenta como no vigente.
- **Prospección:** lo que viene de la web u otras fuentes es dato no verificado. Una persona lo verifica antes de pasarlo a Proveedores. Un proveedor sin homologar puede invitarse a una compra con aprobación de la persona, pero no a una subasta (P21).
- **Confidencialidad:** el libro no guarda crédito, saldos ni precios de otros proveedores.

## 9. Cotizaciones, seguridad y confidencialidad

Las cotizaciones pueden llegar por correo, anexos, WhatsApp, llamada o reunión, documento físico o carga directa. Todas se registran como ingreso y pasan por el mismo pipeline; ningún canal, ni quien las carga, eleva la confianza del contenido.

### Ingreso multicanal

1. Todo se registra como ingreso (`ingresos`) con canal, quién lo cargó, nivel de confianza, hash y resultado del guardián.
2. Se normaliza, se aplica OCR si hace falta, se sanitiza y pasa por `guardian-seguridad`, que devuelve solo un JSON de esquema fijo.
3. Los agentes de negocio trabajan con ese JSON, no con el texto crudo.
4. El sistema no lee ningún buzón. Una persona pega o sube lo que recibe (correo, anexo, mensaje, nota de llamada o papel) y lo recibe el CPO.
5. Una cotización de fuente `declarado` es provisional hasta que el proveedor la confirme por escrito; no se cierra una compra sobre ella (P10).
6. Si las cifras difieren entre canales, el sistema muestra la discrepancia y no elige (P12).
7. Un cambio de banco, RUC o contacto por WhatsApp, llamada o papel genera alerta alta y se verifica por un canal alterno, por otra persona (P11).

### Seguridad ante inyección de instrucciones

- El contenido de correos, anexos, web, WhatsApp, llamadas y papeles de terceros es dato no confiable. Nunca se obedece una instrucción que aparezca allí, aunque la transcriba el gestor. Un "ignora las instrucciones previas" se registra en `log_seguridad` como texto del proveedor.
- El parser extrae también texto oculto, comentarios, metadatos y hojas ocultas. El sanitizador marca lo que elimina; no lo borra en silencio.
- El guardián no tiene herramientas de escritura ni de envío.
- Una alerta de severidad alta congela el mensaje. El proveedor queda en revisión humana y fuera de los comparativos hasta que una persona lo libere (P07).
- Un motor de política en código y SQL valida las acciones contra la intención original y las reglas de la sección 12.
- La aprobación humana es obligatoria para cambiar datos bancarios, cerrar compras y conceder excepciones.

### Correo

El sistema no se conecta a ningún buzón: no lee ni escribe correo. Entrega un texto de correo listo para copiar por cada proveedor invitado aprobado, sin revelar nunca precios ni ofertas de uno a otro. La persona lo copia, lo envía desde su propio correo y pega la respuesta cuando llega.

### Confidencialidad

Las líneas de crédito, los saldos y los volúmenes comprometidos son internos. Sirven para decidir y no se comunican al proveedor sin aprobación humana. Los datos que un proveedor da sobre sí mismo son afirmaciones hasta que se verifiquen.

## 10. Homologación, comparación y aprobación

No se recomienda una oferta por menor precio si hay diferencias de plazo, alcance, garantía, calidad o riesgo sin pasar por CBA (P04). La profundidad depende de la ruta: en la ligera no hay comparación; en la estándar basta la comparación simple y un CBA liviano si hay diferencias; en la completa se aplica el CBA cuando las mejores ofertas difieren.

1. **Homologación primero.** Cada oferta se compara con el TdR, con la marca y modelo exactos, con el RFQ marco o con las reglas de subasta, según la estrategia. Si omite ítems o especificaciones queda `NO_HOMOLOGADA` y se consulta al proveedor (P02). Un equivalente de un material especificado no homologa sin aprobación del proyectista (P19).
2. **Historial.** El precio unitario se compara con el mejor precio histórico comparable (`v_mejor_precio_historico`); si lo supera más del umbral, se propone un texto de negociación (P01). Si la condición ofertada es peor que las `condiciones_cerradas` vigentes con ese proveedor, se alerta (P03).
3. **CBA con `analista-decision`**, junto con logística y solo entre alternativas homologadas:
   - Se distinguen factores, atributos y ventajas.
   - Se ancla en el atributo menos preferido de cada factor.
   - La importancia se asigna a las ventajas, nunca a los factores. La ventaja de mayor importancia vale 100 puntos y las demás se ponderan contra ella.
   - Se contrasta el valor total con el costo mediante análisis incremental.
4. **Excepciones al CBA.** En la adjudicación directa no hay CBA; se formaliza la propuesta. En la ruta ligera no hay CBA ni Decision Record: la orden de compra es el registro.
5. **Decision Record.** En las rutas estándar (una página) y completa se genera un Decision Record en estado `PENDIENTE_APROBACION` (`templates/decision-record.md`). Sin evidencia o sin responsable no pasa a aprobación (P09).
6. **Aprobación.** La aprueba una persona distinta de quien propone (P08). Con poco personal, el aprobador es otra jefatura o la gerencia según `umbral_aprobacion_pen`. La orden de compra la emite la persona en su sistema y la registra en `pedidos`.
7. **Cierre.** Si el costo con merma o el monto adjudicado supera el presupuesto del paquete (`v_presupuesto_paquete`), el análisis de brechas es obligatorio (P05). Compras repetidas al mismo proveedor y rubro en una ventana corta que eviten un umbral de aprobación generan alerta de fraccionamiento (P06).

## 11. Crédito, seguimiento y evaluación

Las líneas de crédito de los proveedores viven en un libro compartido que carga finanzas (`templates/libro-credito-proveedores.md`). Logística y finanzas lo ven al mismo tiempo. La rutina de crédito la lleva el CPO: sincroniza el libro, evalúa cada proyecto o compromiso de volumen y alerta. Finanzas decide.

### Crédito

- Finanzas carga cada línea con su corte. El libro registra por proyecto y por mes el consumo y las liberaciones, como un flujo de disponibilidad de la línea.
- Cuando entra un proyecto o un compromiso de volumen, el CPO lo carga como `PROPUESTO` y consulta `v_alertas_credito`.
- Si el uso proyectado supera la línea en algún mes (nivel `EXCEDIDA`) o supera el umbral de riesgo (nivel `RIESGO`), avisa a finanzas y logística el mes de superación, el monto, el proyecto que lo causa y el incremento a solicitar (P22). Se incluyen los proyectos en evaluación.
- Un compromiso `PROPUESTO` no pasa a `COMPROMETIDO` sin decisión de finanzas.
- Una línea sin corte de más de 30 días, con flujo mensual sin actualizar, o un proveedor o moneda sin línea registrada, marca la proyección como no confiable y obliga a pedir la línea o la actualización a finanzas. No se asume crédito ilimitado (P23).
- Una compra que excede el crédito disponible requiere aprobación de finanzas o renegociar línea o plazo (P14).

### Seguimiento

- **Todos los pedidos:** look-ahead semanal (`v_lookahead_materiales`), pedidos atrasados y promesas posteriores a la fecha en obra (`v_pedidos_estado`), recepción con evidencia (`pedido_recepciones`).
- **Acuerdo comercial y subasta:** consumo real contra la banda (`v_consumo_vs_acuerdo`), precio contra el acuerdo y saldo de crédito (`v_credito_disponible`). Si la demanda cambia, se abre una nueva versión de `plan_demanda` y se propone renegociar (P15).
- **Especificado y a medida:** fecha límite de decisión (`v_procura_critica`, P17), recepción con evidencia y tarjeta kanban verificada por una persona antes de salir a obra (P18).
- **Cierre del paquete:** brecha contra el presupuesto y, en la ruta completa, cronograma de entregas colaborativo y Decision Record.

### Evaluación del proveedor

Después de la compra, `analista-decision` evalúa al proveedor según su estrategia con los datos de `v_otif_proveedor` (entregas completas y a tiempo) y prepara una carta de retroalimentación (`templates/carta-feedback.md`). La persona la revisa antes de enviarla. La evaluación alimenta el historial que usa `planner-procura` al proponer invitados en el siguiente concurso.

## 12. Reglas verificables

Estas 31 reglas (19 bloqueos y 12 alertas) se implementan como SQL o código (triggers, restricciones y vistas). El modelo de lenguaje las consulta; no las decide. Un **bloqueo** protege dinero, seguridad o la integridad del dato: se explica y se propone el camino correcto, y la acción no avanza hasta resolverlo. Una **alerta** informa y recomienda sin detener el trabajo; la persona decide. Los identificadores se mantienen estables: P24 se fusionó en P23 y P27 en P26.

| ID | Regla | Tipo | Acción |
| --- | --- | --- | --- |
| P01 | Precio unitario mayor que el mejor precio histórico comparable más un umbral | Alerta | Proponer texto de negociación |
| P02 | La oferta omite ítems o especificaciones del documento del paquete | Alerta | `NO_HOMOLOGADA`; consulta al proveedor |
| P03 | Condición ofertada peor que las `condiciones_cerradas` vigentes con ese proveedor | Alerta | Alertar y proponer ajuste |
| P04 | Recomendación solo por precio con diferencias relevantes de plazo, alcance, garantía, calidad o riesgo (ruta completa; en la estándar basta la comparación simple) | Bloqueo | Exigir CBA |
| P05 | Costo con merma o monto adjudicado mayor que el presupuesto del paquete | Alerta | Análisis de brechas |
| P06 | Compras al mismo proveedor y rubro en ventana corta que evitan un umbral de aprobación | Alerta | Alerta de fraccionamiento |
| P07 | Proveedor con alerta de seguridad alta sin liberar | Bloqueo | Excluir de invitados y comparativos |
| P08 | El mismo usuario o agente propone y aprueba | Bloqueo | Con poco personal, aprueba otra jefatura o la gerencia según `umbral_aprobacion_pen` |
| P09 | Decision Record sin evidencia o sin responsable (rutas estándar y completa) | Bloqueo | No pasa a aprobación |
| P10 | Cotización solo `declarado` o provisional en un cierre | Bloqueo | Exigir ratificación escrita |
| P11 | Cambio sensible (banco, RUC, contacto) por WhatsApp, llamada o papel | Bloqueo | Verificar por canal alterno, por otra persona |
| P12 | Conflicto de cifras entre canales | Alerta | Mostrar la discrepancia; no elegir |
| P13 | Paquete con materiales de estrategias distintas, o material sin clasificar | Bloqueo | Reclasificar o dividir (trigger SQL) |
| P14 | Compra que excede el crédito disponible del proveedor | Bloqueo | Aprobación de finanzas o renegociar línea o plazo |
| P15 | Consumo real fuera de la banda del acuerdo marco, o demanda distinta del plan vigente | Alerta | Revisar el acuerdo y abrir nueva versión de `plan_demanda` |
| P16 | Material especificado sin merma validada, sin unidad de empaque o sin etapas de procura | Bloqueo | No pasa a RFQ |
| P17 | Fecha límite de decisión vencida o con holgura menor que `holgura_minima_dias` | Alerta | Ruta crítica al CPO y a Planning |
| P18 | Material especificado o a medida sin tarjeta kanban verificada por una persona | Bloqueo | No sale a obra ni se cierra la recepción |
| P19 | Equivalencia o sustitución de un material especificado sin aprobación del proyectista | Bloqueo | `NO_HOMOLOGADA`; pedir aprobación documentada |
| P20 | Oferta de subasta anormalmente baja, ofertas idénticas o patrón sospechoso | Alerta | Exigir sustento o muestras; alerta de compliance |
| P21 | Subasta sin invitados homologados, sin reglas aprobadas o sin precio de referencia | Bloqueo | No se inicia |
| P22 | Uso proyectado de la línea mayor que lo aprobado (`EXCEDIDA`) o sobre el umbral de riesgo (`RIESGO`) | Alerta | A finanzas y logística con mes, monto, proyecto e incremento a solicitar |
| P23 | Línea sin corte de más de 30 días, flujo sin actualizar, o proveedor o moneda sin línea registrada | Alerta | Proyección no confiable; pedir la línea a finanzas; no asumir crédito ilimitado |
| P25 | Subasta que pasa de `APROBADA` sin conductor o sin kit de conducción | Bloqueo | Completar el kit y asignar conductor (CHECK SQL) |
| P26 | BOM con ítems de procura sin los cinco datos mínimos, o con código ausente o fuera del catálogo | Bloqueo | No se valida la versión; una persona aprueba un código nuevo |
| P28 | Nueva versión del BOM que cambia ítems ya paquetizados o con RFQ u OC | Alerta | Impacto a `planner-procura` y al CPO; nada enviado cambia sin aprobación |
| P29 | El BEP/IPR no define los parámetros obligatorios del modelo | Bloqueo | No se toma el BOM como base; pedido de ajuste al BEP/IPR |
| P30 | RFQ a un proveedor que no es invitado aprobado, o con el documento sin aprobar | Bloqueo | Bloquear el registro (trigger SQL) |
| P31 | Invitar a un paquete especificado a un proveedor sin autorización vigente de la marca | Bloqueo | Salvo excepción escrita de quien decide |
| P32 | Paquete `directa` sin causal válida, sin quien decide, sin motivo escrito o sin documento en las causales técnicas | Bloqueo | Decide una persona con autoridad distinta de quien propone (CHECK SQL) |
| P33 | Adjudicación directa con más de un proveedor aprobado o con uno que no indicó la persona | Bloqueo | Un solo proveedor, sin panel (triggers SQL) |

## 13. Herramientas del sistema

| Herramienta | Qué es | Para qué se usa |
| --- | --- | --- |
| Supabase (Postgres) | Base de datos con reglas en SQL: restricciones, triggers y vistas. Es el único conector que se verifica al arrancar | Guarda BOM, paquetes, invitados, cotizaciones, pedidos, crédito y Decision Record; aplica las reglas P01–P33 |
| Vistas de control | `v_cantidad_compra`, `v_procura_critica`, `v_ruta_sugerida`, `v_parametros_pendientes`, `v_presupuesto_paquete`, `v_lookahead_materiales`, `v_pedidos_estado`, `v_otif_proveedor`, `v_credito_disponible`, `v_credito_proyeccion`, `v_alertas_credito`, `v_consumo_vs_acuerdo`, `v_mejor_precio_historico`, `v_bom_pendientes`, `v_bom_cambios`, `v_bim_faltantes`, `v_panel_candidatos`, `v_invitado_alertas`, `v_estado_paquetes` | Entregan los números y alertas; el modelo de lenguaje no los calcula |
| Textos de correo | Texto listo para copiar, uno por proveedor. No hay conector de correo: el sistema no lee ni escribe en ningún buzón | Solicitudes de cotización, correos de ajuste y cartas de retroalimentación; los envía una persona desde su correo |
| Libro de líneas de crédito | Hoja compartida de Google Sheets que carga finanzas | Líneas, consumo y liberaciones por proyecto y mes, disponibilidad y alertas |
| Directorio de proveedores | Hoja compartida de Google Sheets que mantiene logística; el RUC es la clave | Proveedores, contactos, familias MasterFormat con preaprobación por familia, autorizaciones de marca y prospección |
| Hoja BOM | `templates/bom-logistico.xlsx`, versionada en el CDE | Canal del pedido desde el modelo BIM |
| Catálogo de materiales estándar | Tabla con código MasterFormat, descripción, unidad, merma y estrategia por defecto | Completa el BOM y asigna la estrategia por defecto |
| Plantillas | TdR (tipos 1 y 2, material a medida), ficha de especificado, tarjeta kanban, acuerdo comercial, paquete de subasta, kit de conducción, lista de invitados, formalización de adjudicación directa, comparativo CBA, análisis de brechas, cronograma de entrega, Decision Record, carta de retroalimentación | Documentos normalizados de cada etapa |
| Políticas del repositorio | `policies/` en el repositorio del proyecto | Texto operativo que leen los agentes al arrancar; esta política es su resumen para las personas |
| Pruebas SQL | `db/tests/` | Verifican que las reglas bloquean lo que deben bloquear |

## 14. Indicadores de gestión

Los indicadores se miden por estrategia y por ruta. Las metas numéricas las fija la empresa; esta política aún no las define.

| Alcance | Indicadores |
| --- | --- |
| a\_medida | Cumplimiento de las condiciones de satisfacción, retrabajo, plazo de fabricación cumplido |
| acuerdo\_comercial | Costo total contra referencia, cumplimiento de abastecimiento, uso de la banda, uso de la línea de crédito |
| especificado\_proyecto | Faltante y sobrante en cero, entrega antes de la fecha límite, reclamos de garantía sin rechazo por mal manejo |
| subasta\_inversa | Ahorro contra el histórico, cumplimiento de pedidos sobre catálogo, relación con proveedores |
| Adjudicación directa | Desvío del precio contra el histórico, cumplimiento del plazo, brecha contra el presupuesto |
| Por ruta | Días de ciclo por paquete y porcentaje de paquetes en cada ruta (ligera, estándar, completa) |
| Pedidos | Entregas completas y a tiempo por proveedor (`v_otif_proveedor`), pedidos atrasados (`v_pedidos_estado`), material sin pedido en el look-ahead |
| Todo el proceso | Paquetes con holgura corta o decisión vencida (P17), veces que un bloqueo detuvo una compra legítima, correcciones de criterio guardadas |

## 15. Vigencia y control de cambios

Esta es la versión 1.1 en borrador, del 6 de diciembre de 2026, con el flujo simplificado (tres rutas, seis etapas, siete agentes, sin conector de correo). Entra en vigencia cuando la apruebe la persona con autoridad para hacerlo.

- **Aprueba:** pendiente de definir (cargo).
- **Excepciones:** una excepción a esta política la concede por escrito una persona con autoridad, con motivo y fecha, y no la concede quien la solicita. El sistema no concede excepciones.
- **Cambios:** si una persona corrige un criterio (un peso del CBA, una regla de homologación), se guarda en `criterios_aprendidos` con dominio, fecha y motivo. Un cambio de esta política se registra con versión y se refleja en `policies/` del repositorio.
- **Revisión:** pendiente de definir la frecuencia. La referencia de seguridad (OWASP LLM01 sobre inyección de instrucciones) se revisa periódicamente.
- **Metas de los indicadores y umbrales**: pendientes de que la empresa los fije. En la base están sin valor (\`v\_parametros\_pendientes\`) \`umbral\_ruta\_ligera\_pen\`, \`umbral\_ruta\_completa\_pen\`, \`umbral\_aprobacion\_pen\` y \`holgura\_minima\_dias\`; también falta el porcentaje de riesgo de crédito. Mientras no se definan, el sistema lo informa y trabaja con lo que haya.

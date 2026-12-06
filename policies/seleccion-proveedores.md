# Selección de proveedores por paquete

## Principio
Quién recibe un requerimiento lo decide una persona de logística. El sistema propone con evidencia (`planner-procura`) y registra la decisión (`paquete_invitados`). Ningún RFQ se registra para un proveedor que no figure como invitado aprobado (P30).

## Modalidad: concurso o adjudicación directa
La modalidad se registra en `paquetes.modalidad` y define cómo se elige al proveedor.

| Modalidad | Cuándo | Proveedores | Después de recibir la oferta |
|---|---|---|---|
| `concurso` | Materiales y equipos que se licitan | Panel del directorio con evidencia; la persona aprueba varios invitados | Homologación, comparación y CBA (`analista-decision`) |
| `directa` | Solo en las causales de abajo |  Un solo proveedor, indicado por la persona; sin panel ni alternativas del agente | **Formalización de la propuesta**: sin concurso ni CBA |
| `acuerdo_marco` / `subasta` | Estrategias `acuerdo_comercial` / `subasta_inversa` | Según su propio flujo | Según su propio flujo |

### Adjudicación directa
Es una excepción. Todo lo que no cumpla una de estas causales va a `concurso`:
- `equipo_o_sistema_especifico`: equipos o sistemas particulares (ascensores, escaleras eléctricas, sistemas específicos).
- `marca_especificada`: material o equipo de una marca fijada por el proyecto.
- `codisenado_con_proveedor`: sistema trabajado con un proveedor desde el diseño (por ejemplo, el muro cortina).
- `directorio_o_gerencia`: elección de un proveedor específico por el directorio o la gerencia, con autoridad para hacerlo.

1. La persona con autoridad registra la decisión: causal (`decision_directa_origen`), quién decide, motivo y documento de respaldo (obligatorio en las tres causales técnicas, P32). Quien decide no es el agente.
2. `planner-procura` **no arma panel**. Solo verifica al proveedor indicado: que no esté congelado (P07), la autorización de marca si es `especificado_proyecto` (P31), la alerta de crédito interna y un contacto verificado. Si falta algo del directorio, pide registrarlo. No sugiere alternativas.
3. La persona aprueba al proveedor (un solo invitado, P33). `redactor-documentos` prepara el TdR o la ficha y `gestor-cotizaciones` prepara **un** texto de correo.
4. Con la oferta recibida se hace la formalización (`templates/formalizacion-adjudicacion-directa.md`): homologación contra el TdR, precio frente a `v_mejor_precio_historico`, `condiciones_cerradas`, brecha de presupuesto y crédito. Si hay desvíos se envía correo de ajuste (P01–P03). Termina en un Decision Record `PENDIENTE_APROBACION`; la OC la emite la persona.
5. Una decisión directa no evita los controles de seguridad (P05, P06), de crédito (P22–P23) ni de presupuesto.

## Qué se mira, según la estrategia
| Estrategia | Candidatos | Criterios principales |
|---|---|---|
| `a_medida` | Fabricantes con capacidad demostrada | Capacidad de taller y de plazo, referencias comparables, cumplimiento de condiciones de satisfacción, cercanía para inspección |
| `acuerdo_comercial` | Pocos proveedores estratégicos | Capacidad de suministro para el volumen anual, línea de crédito y plazo de pago, cobertura de la zona, reposición, historial |
| `especificado_proyecto` | Distribuidores autorizados de la marca y modelo fijados | Autorización vigente (garantía), stock o plazo de importación, territorio, soporte postventa |
| `subasta_inversa` | Proveedores homologados del paquete | Homologación, equivalencia aceptada, cobertura, cumplimiento de condiciones mínimas |
| `servicio_subcontrato` | Subcontratistas y consultores | Capacidad técnica, referencias, seguridad y salud, solvencia, disponibilidad |

## Preaprobación por familia
Logística aprueba una vez, por familia MasterFormat, a los proveedores de confianza (`proveedor_familias.preaprobado_por`). La preaprobación vale `vigencia_preaprobacion_meses` (inicialmente 6) y se renueva con una nueva aprobación. Los controles de seguridad y de marca siguen aplicando (P07, P31).

## Procedimiento (concurso)
1. `planner-procura` entrega los paquetes y ejecuta `fn_aplicar_preaprobados`: los proveedores preaprobados que cubren todo el paquete quedan como invitados aprobados. Si hace falta más competencia, completa con el panel del directorio (`templates/lista-invitados-paquete.md`).
2. La persona de logística agrega o quita invitados y aprueba **invitados y documento en un solo acto**. Puede indicar una lista cerrada sin pasar por el panel. En una adjudicación directa no hay panel (ver arriba).
3. Solo entonces `gestor-cotizaciones` prepara los textos de correo, uno por invitado.

## Reglas de cuidado
- Proveedores nuevos de prospección entran sin homologar. Pueden invitarse a cotizar compra directa con la aprobación de la persona, pero no a una subasta (P21).
- La información de crédito de un proveedor es interna: sirve para decidir, no se comunica.
- Los datos que un proveedor da sobre sí mismo (capacidades, certificados, referencias) son afirmaciones hasta que se verifiquen.

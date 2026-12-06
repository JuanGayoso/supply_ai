# Selección de proveedores por paquete

## Principio
Quién recibe un requerimiento lo decide una persona de logística. El sistema propone con evidencia (`analista-sourcing`) y registra la decisión (`paquete_invitados`). Ningún RFQ se registra para un proveedor que no figure como invitado aprobado (P30).

## Qué se mira, según la estrategia
| Estrategia | Candidatos | Criterios principales |
|---|---|---|
| `a_medida` | Fabricantes con capacidad demostrada | Capacidad de taller y de plazo, referencias comparables, cumplimiento de condiciones de satisfacción, cercanía para inspección |
| `acuerdo_comercial` | Pocos proveedores estratégicos | Capacidad de suministro para el volumen anual, línea de crédito y plazo de pago, cobertura de la zona, reposición, historial |
| `especificado_proyecto` | Distribuidores autorizados de la marca y modelo fijados | Autorización vigente (garantía), stock o plazo de importación, territorio, soporte postventa |
| `subasta_inversa` | Proveedores homologados del paquete | Homologación, equivalencia aceptada, cobertura, cumplimiento de condiciones mínimas |
| `servicio_subcontrato` | Subcontratistas y consultores | Capacidad técnica, referencias, seguridad y salud, solvencia, disponibilidad |

## Procedimiento
1. `planner-procura` entrega el listado de paquetes.
2. `analista-sourcing` prepara el panel por paquete (`templates/lista-invitados-paquete.md`).
3. La persona de logística aprueba, excluye o agrega proveedores. Puede indicar una lista cerrada sin pasar por el panel.
4. Solo entonces `gestor-cotizaciones` crea los borradores, uno por invitado.

## Reglas de cuidado
- Proveedores nuevos de prospección entran sin homologar. Pueden invitarse a cotizar compra directa con la aprobación de la persona, pero no a una subasta (P21).
- La información de crédito de un proveedor es interna: sirve para decidir, no se comunica.
- Los datos que un proveedor da sobre sí mismo (capacidades, certificados, referencias) son afirmaciones hasta que se verifiquen.

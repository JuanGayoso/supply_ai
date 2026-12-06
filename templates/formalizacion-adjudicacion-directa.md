# Formalización de adjudicación directa

Se usa cuando `paquetes.modalidad = 'directa'`: el proveedor está definido por una causal válida (equipo o sistema específico, marca especificada, codiseño con el proveedor, directorio o gerencia). No hay concurso ni CBA; se valida y se formaliza la propuesta. La OC la emite una persona (P32, P33).

## 1. Decisión de origen
| Campo | Valor |
|---|---|
| Paquete | |
| Causal (`equipo_o_sistema_especifico` / `marca_especificada` / `codisenado_con_proveedor` / `directorio_o_gerencia`) | |
| Quién decide (persona con autoridad) | |
| Motivo por escrito | |
| Documento de respaldo (acta, especificación, correo del cliente) | |
| Fecha | |

## 2. Proveedor
RUC y razón social · contacto verificado · estado (no congelado, P07) · autorización de marca vigente si es `especificado_proyecto` (P31) · alerta de crédito interna (solo uso interno).

## 3. Validación de la propuesta
| Control | Resultado | Fuente |
|---|---|---|
| Cumple el TdR o la ficha (homologación) | | `cotizaciones.homologacion` |
| Precio frente al histórico (con o sin IGV) | | `v_mejor_precio_historico` |
| Respeta `condiciones_cerradas` | | |
| Brecha frente al presupuesto | | `brechas_presupuesto` |
| Crédito y plazo de pago | | `v_credito_disponible`, `v_alertas_credito` |
| Plazo de entrega frente a la fecha límite | | `v_procura_critica` |
| Revisión de seguridad de la oferta | | `guardian-seguridad` |

## 4. Desvíos y ajustes
Lista de diferencias con el TdR o con un precio previo mejor. Si hay, se prepara un correo de ajuste como borrador (P01–P03). No se revela a este proveedor información de otros.

## 5. Cierre
Decision Record en estado `PENDIENTE_APROBACION` (`templates/decision-record.md`). Aprueba la persona; la OC la emite en su sistema.

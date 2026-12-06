# Libro compartido de líneas de crédito de proveedores
Archivo único (Google Sheets) que **finanzas llena** y que **finanzas y logística leen**. Es confidencial: acceso solo a finanzas, logística y compras. La rutina de crédito del CPO lo lee, lo sincroniza con la base y escribe en él las alertas; no comparte nada con proveedores.

## Pestañas
| Pestaña | Quién escribe | Contenido |
|---|---|---|
| `Instrucciones` | — | Cómo llenar, reglas y glosario |
| `Lineas_Credito` | Finanzas | Una fila por proveedor y moneda: línea aprobada, saldo utilizado al corte, fecha de corte, plazo de pago, vigencia, condiciones, quién actualizó |
| `Flujo_Proyectos` | Finanzas y logística | Una fila por movimiento: proveedor, proyecto, mes, **consumo** (usa la línea) o **liberación** (devuelve disponibilidad al pagar), monto, estado, concepto |
| `Disponibilidad` | Fórmulas | Matriz proveedor × mes: utilizado proyectado, disponible y semáforo |
| `Alertas` | Fórmulas | Por proveedor: primer mes de riesgo/exceso, exceso máximo, incremento mínimo y recomendado |
| `Registro_Agente` | Agente | Alertas redactadas por el agente (fecha, proveedor, proyecto detonante, monto, propuesta) y pendientes de decisión |

## Reglas de llenado
- Meses siempre como primer día del mes (`2027-03-01`). Importes sin IGV o con IGV: una sola convención, indicada en `Instrucciones`.
- Estados del flujo: `PROPUESTO` (proyecto en evaluación, aún no entra), `PROYECTADO`, `COMPROMETIDO`, `CERRADO`, `ANULADO`.
- Un proyecto nuevo se carga **primero como `PROPUESTO`**: así se ve el efecto en la línea antes de aprobarlo (P22).
- El saldo utilizado de `Lineas_Credito` ya incluye lo ocurrido hasta la fecha de corte; el flujo solo registra meses posteriores al corte. Al actualizar el corte se actualiza el saldo.
- Cálculo (igual que `v_credito_proyeccion` / `v_alertas_credito`): utilizado del mes = saldo al corte + Σ(consumos − liberaciones) hasta ese mes. Exceso = utilizado − línea. Incremento mínimo = exceso máximo; recomendado = utilizado pico ÷ umbral − línea, redondeado al millar (umbral por defecto 85 %).
- Si el corte tiene más de 30 días, la proyección se marca no confiable (P23).

## Implementación en Google Sheets
- Capacidad actual del libro: 30 proveedores (filas 2 a 31 de `Lineas_Credito`), 12 meses desde el mes en curso, 499 movimientos en `Flujo_Proyectos`. Para más proveedores, copiar hacia abajo las fórmulas de `Disponibilidad` y `Alertas`.
- `Disponibilidad` y `Alertas` están protegidas con aviso (solo advertencia) para que nadie escriba sobre las fórmulas. Semáforo: rojo si la línea se excede, amarillo si el uso supera el umbral (celda C2 de `Disponibilidad`).
- El libro trae una fila de ejemplo ("EJEMPLO ... (borrar)") que reproduce la prueba `db/tests/test_credito_flujo.sql`: exceso de 350,000 en el segundo mes por un proyecto `PROPUESTO` e incremento recomendado de 589,000. Se borra al cargar datos reales.
- La dirección del libro no se guarda en este repositorio (es público). El agente la recibe de la persona que lo opera, y el acceso lo gestiona Finanzas desde Compartir de Google.
- Las columnas de `Registro_Agente` espejan `v_alertas_credito`; las fórmulas del libro y la vista SQL deben dar el mismo resultado. Si difieren, el agente lo reporta (no elige una).

# Ficha de material especificado por el proyecto — {{material}}
Estrategia: `especificado_proyecto` · Proyectista: · Plano / especificación: · Fecha requerida en obra:

## 1. Identificación exacta
Marca · Modelo · Código de fabricante · Acabado / color / calibre
¿Lote único requerido (tono o calibre)? ☐ Sí ☐ No
Sustitutos: ninguno, salvo aprobación documentada del proyectista (`equivalencias_aprobadas`).

## 2. Cantidad (calculada en SQL: `v_cantidad_compra`)
| Ambiente / zona | Metrado neto | Unid. |
|---|---|---|
Metrado neto total:
Factor de desperdicio: [dato pendiente de confirmar] · Fuente: · Validado por:
Reposición futura:
Unidad de empaque:
**Cantidad a comprar:** (resultado de la vista, no se calcula a mano)

## 3. Ruta de procura (hacia atrás desde la fecha requerida en obra) — `procura_etapas`
| Etapa | Días | ¿Ruta crítica? | Fuente / confirmado por |
|---|---|---|---|
| Aprobación de muestras | | | |
| Decisión y emisión de OC | | | |
| Fabricación / producción | | | |
| Tránsito | | | |
| Nacionalización / aduanas | | | |
| Transporte a obra | | | |
| Recepción e inspección | | | |
| Colchón | | | |
**Fecha límite de decisión** (`v_procura_critica`):

## 4. Proveedores
Distribuidores autorizados a consultar (con carta de autorización) · precio de proyecto · stock · garantía de fábrica.

## 5. Documentos exigidos al proveedor
☐ Manual de instalación ☐ Manual de mantenimiento ☐ Condiciones de garantía de fábrica ☐ Certificados ☐ Ficha técnica
(Son datos no confiables hasta pasar por `guardian-seguridad`.)

## 6. Recepción
Checklist: cantidad, lote, daños, fotos. Plazo de reclamo:

## 7. Cartilla / tarjeta kanban
Estado: ☐ Borrador ☐ Verificada por (persona): ☐ Entregada a obra

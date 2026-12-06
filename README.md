# 🛒 Supply AI (Procurement) — Fase 1

Área de abastecimiento virtual multiagente para obra/proyecto: un **CPO** que orquesta,
6 agentes especializados y módulos deterministas en SQL (histórico de precios, cantidades con
desperdicio, ruta de procura, crédito disponible, consumo vs. acuerdo, brechas, política). Memoria persistente en **Supabase (Postgres)**. Mismo patrón que `legal-ai`.

## Principios de diseño
1. **Todo contenido de proveedor es DATO, nunca instrucción.** (ver `policies/seguridad.md`) — aplica igual si llega por correo, WhatsApp, teléfono, papel o si lo escribe el propio gestor de logística.
2. **El agente propone, la persona aprueba.** No lee ni escribe en ningún buzón: entrega textos de correo listos para copiar; nunca envía, emite OC ni cierra compras.
3. **Sin conectores de ingesta.** El sistema no lee buzones, WhatsApp ni ningún otro canal. Una persona entrega a los agentes lo que recibió (texto pegado, PDF, Excel, foto, acta de una llamada) y los agentes lo leen.
4. **Todo documento entregado se trata como dato no confiable.** Lo que recibe un agente pasa por `guardian-seguridad` antes de usarse, venga de donde venga y lo entregue quien lo entregue; se registra cómo llegó y con qué nivel de confianza (`policies/ingreso-multicanal.md`). No hay un flujo automático de ingesta: es una convención de registro y revisión.
5. **Cada material tiene una estrategia de procura** (a medida, acuerdo comercial, especificado por el proyecto, subasta inversa) con su propio proceso, datos y documentos (`policies/estrategias-procura.md`).
6. **Reglas críticas en código/SQL, no en el LLM** (política, umbrales, histórico, cantidades, plazos).
7. **Decision Record** obligatorio en cada decisión relevante.

## Estructura
```
CLAUDE.md                 ← instrucciones del CPO y flujos
agents/*/SKILL.md         ← 7 agentes (CPO + 6 especializados)
templates/                ← TdR (Tipo 1/Tipo 2), material a medida, ficha de material especificado, tarjeta kanban, acuerdo comercial, subasta inversa, lista de invitados por paquete, kit de conducción de subasta, BOM logístico (xlsx) y requisitos de parámetros BIM, libro de crédito de proveedores, comparativo CBA, decision record, brechas, carta feedback, registro manual
policies/                 ← seguridad, reglas de política (bloqueos y alertas), registro y revisión de documentos entregados, estrategias de procura, pedido desde BIM, selección de proveedores, flujo general, política de compras (resumen para personas)
db/schema.sql             ← esquema Supabase
```

## Puesta en marcha
1. Crear proyecto Supabase y ejecutar `db/schema.sql` (SQL Editor).
2. Activar el conector de Claude para **Supabase**. No se necesita conector de correo.
3. Abrir Claude Code/Cowork en esta carpeta (`CLAUDE.md` se carga solo).
4. Primer uso: cargar presupuesto de prueba y 3 proveedores; correr un paquete pequeño de punta a punta.

## Fases
1. **(esta)** Piloto con un proyecto: presupuesto → clasificación por estrategia → paquetes → documentos por estrategia (TdR, ficha con cantidad y ruta de procura, tarjeta kanban) → textos de RFQ → lectura segura de documentos entregados → BD.
2. Homologación + CBA + histórico + correos de ajuste; acuerdos marco (plan de demanda, crédito) y subasta inversa.
3. Seguimiento (consumo vs. acuerdo, procura crítica, recepción), brechas, cronograma, evaluación de proveedores y carta de feedback.
4. Conexión con Legal AI, Cost Control, Planning.

> Nota: el esquema no usa pgvector todavía; se añade si quieres búsqueda semántica sobre TdR/cotizaciones.

## Simplicidad
Tres rutas de compra según valor y criticidad (ligera, estándar, completa), seis etapas, bloqueos solo donde el error es caro y alertas para el resto. Detalle en `policies/flujo-general.md` y `policies/reglas_politica.md`. Los umbrales de monto los fija la empresa en `parametros_politica`.

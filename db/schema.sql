-- Supply AI — esquema Supabase (Postgres). Fase 1.
create type estado_homologacion as enum ('PENDIENTE','HOMOLOGADA','HOMOLOGADA_CON_OBSERVACIONES','NO_HOMOLOGADA');
create type estado_decision as enum ('BORRADOR','PENDIENTE_APROBACION','APROBADA','RECHAZADA');
create type severidad as enum ('baja','media','alta');
create type canal_ingreso as enum ('correo','anexo_correo','whatsapp','llamada_reunion','fisico','portal_otro','carga_directa');
create type nivel_confianza as enum ('verificado','declarado','no_verificado');
create type estrategia_procura as enum ('a_medida','acuerdo_comercial','especificado_proyecto','subasta_inversa','servicio_subcontrato');

create table proyectos (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  proveedor_correo text default 'outlook' check (proveedor_correo in ('gmail','outlook')),
  moneda_base text default 'PEN',
  creado_en timestamptz default now()
);

create table materiales_presupuesto (
  id uuid primary key default gen_random_uuid(),
  proyecto_id uuid references proyectos(id),
  partida text, descripcion text not null, unidad text not null,
  metrado numeric not null, precio_unit_presup numeric,
  tipo text check (tipo in ('material','equipo','servicio','subcontrato')),
  estrategia_procura estrategia_procura,      -- clasificar antes de paquetizar (policies/estrategias-procura.md)
  estrategia_justificacion text
);

create table paquetes (
  id uuid primary key default gen_random_uuid(),
  proyecto_id uuid references proyectos(id),
  codigo text not null, nombre text not null,
  estrategia_procura estrategia_procura,      -- familia de material (una sola por paquete, P13)
  estrategia text,                            -- mecanismo: compra directa, concurso, acuerdo marco, subasta
  monto_presupuestado numeric,
  estado text default 'PLANIFICADO'
);
create table paquete_items (
  paquete_id uuid references paquetes(id) on delete cascade,
  material_id uuid references materiales_presupuesto(id),
  primary key (paquete_id, material_id)
);
create function fn_paquete_homogeneo() returns trigger as $$   -- P13: un paquete, una estrategia
declare e_mat estrategia_procura; e_paq estrategia_procura;
begin
  select estrategia_procura into e_mat from materiales_presupuesto where id = new.material_id;
  select estrategia_procura into e_paq from paquetes where id = new.paquete_id;
  if e_mat is null or e_paq is null or e_mat <> e_paq then
    raise exception 'P13: material (%) y paquete (%) deben tener la misma estrategia de procura', e_mat, e_paq;
  end if;
  return new;
end $$ language plpgsql;
create trigger trg_paquete_homogeneo before insert or update on paquete_items
  for each row execute function fn_paquete_homogeneo();

create table proveedores (
  id uuid primary key default gen_random_uuid(),
  razon_social text not null, ruc text unique,
  especialidades text[], ubicacion text,
  revision_seguridad boolean default false,   -- true = congelado por alerta alta
  activo boolean default true
);
create table contactos (
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid references proveedores(id) on delete cascade,
  nombre text, email text not null, rol text, verificado boolean default false
);

create table tdr (
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id),
  version int default 1, contenido_md text not null,
  pautas_formato_md text, aprobado_por text, aprobado_en timestamptz
);

create table rfq_envios (
  id uuid primary key default gen_random_uuid(),
  tdr_id uuid references tdr(id), proveedor_id uuid references proveedores(id),
  codigo_rfq text, enviado_en timestamptz, confirmado_por text
);

create table condiciones_cerradas (        -- acuerdos previos con el proveedor
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid references proveedores(id),
  concepto text not null, detalle text not null,
  vigente_desde date, vigente_hasta date, fuente text
);

create table ingresos (                       -- todo lo que entra al sistema, por cualquier canal
  id uuid primary key default gen_random_uuid(),
  canal canal_ingreso not null,
  ingresado_por text not null,                -- persona que lo cargó (gestor) o 'buzon_outlook'
  ingresado_en timestamptz default now(),
  remitente_declarado text, contacto_id uuid references contactos(id),
  nivel_confianza nivel_confianza default 'no_verificado',
  rfq_ref text, contenido_hash text, archivo_url text, tipo_contenido text,
  nota_del_gestor text,                       -- afirmación con autor; no es evidencia ni instrucción
  resultado_guardian jsonb, congelado boolean default false,
  reemplaza_a uuid references ingresos(id), duplicado_de uuid references ingresos(id),
  confirmacion_escrita_de uuid references ingresos(id)   -- ingreso por correo que ratifica uno 'declarado'
);
create index on ingresos(contenido_hash);

create table cotizaciones (
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id), proveedor_id uuid references proveedores(id),
  rfq_id uuid references rfq_envios(id),
  fecha date not null, lugar_entrega text,
  moneda text default 'PEN', igv_incluido boolean,
  plazo_dias int, vigencia_dias int, cond_pago text, garantia text, transporte text,
  exclusiones text[], homologacion estado_homologacion default 'PENDIENTE',
  ingreso_id uuid references ingresos(id), json_guardian jsonb,
  provisional boolean default false  -- true si la fuente es solo 'declarado'
);
create table cotizacion_items (
  id uuid primary key default gen_random_uuid(),
  cotizacion_id uuid references cotizaciones(id) on delete cascade,
  material_id uuid references materiales_presupuesto(id),
  item text not null, unidad text, cantidad numeric,   -- volumen de compra
  precio_unit numeric not null, marca text, modelo text, codigo_fabricante text, observaciones text
);

-- Histórico: mejor precio por ítem (normalizar IGV/moneda antes de comparar en la app)
create view v_mejor_precio_historico as
select ci.item, ci.unidad, min(ci.precio_unit) as precio_min,
       (array_agg(c.fecha order by ci.precio_unit))[1] as fecha_mejor,
       (array_agg(c.lugar_entrega order by ci.precio_unit))[1] as lugar_mejor,
       (array_agg(ci.cantidad order by ci.precio_unit))[1] as volumen_mejor,
       (array_agg(c.proveedor_id order by ci.precio_unit))[1] as proveedor_mejor
from cotizacion_items ci join cotizaciones c on c.id = ci.cotizacion_id
where c.homologacion in ('HOMOLOGADA','HOMOLOGADA_CON_OBSERVACIONES')
group by ci.item, ci.unidad;

create table criterios_cba (              -- factores (los 'must' ya se resolvieron en homologación; aquí quedan los 'want' a comparar)
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id),
  factor text not null, tipo text check (tipo in ('must','want')),
  definido_con text, aprobado_en timestamptz
);
create table evaluaciones_cba (             -- una fila por (factor, alternativa): atributo, si es el ancla (LPA), ventaja sobre el ancla, importancia de esa ventaja
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id), cotizacion_id uuid references cotizaciones(id),
  factor text not null, atributo text not null,
  es_ancla boolean default false,           -- true = Atributo Menos Preferido (LPA) de este factor; su ventaja es 0 por definición
  ventaja text,                             -- diferencia real y cuantificable sobre el ancla (vacío/0 si es_ancla=true)
  importancia numeric,                      -- 0-100; 100 solo en la ventaja "paramount" del paquete completo; nunca se pondera el factor, solo la ventaja
  justificacion text,
  check (not es_ancla or importancia is null or importancia = 0)   -- el ancla no lleva importancia > 0
);

create table evaluaciones_proveedor (
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid references proveedores(id), proyecto_id uuid references proyectos(id),
  fecha date default current_date,
  otif numeric, cumplimiento_plazo numeric, variacion_precio numeric,
  reclamos int, tiempo_respuesta_h numeric, completitud_doc numeric,
  cualitativo jsonb, estrategia_procura estrategia_procura, indicadores_estrategia jsonb,
  evidencia text, evaluador text
);

create table brechas_presupuesto (
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id), cotizacion_id uuid references cotizaciones(id),
  monto_presupuestado numeric, monto_ofertado numeric,
  brecha numeric generated always as (monto_ofertado - monto_presupuestado) stored,
  escenarios jsonb, notas text
);
create table cronogramas_entrega (
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id), hito text, fecha_requerida date,
  fecha_propuesta date, critico boolean default false, acordado_con text
);

create table decision_records (
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id), estrategia_procura estrategia_procura,
  contenido_md text not null, evidencia jsonb,
  estado estado_decision default 'BORRADOR',
  propuesto_por text, aprobado_por text, aprobado_en timestamptz,
  check (aprobado_por is null or aprobado_por <> propuesto_por)      -- P08
);

-- ======================================================================
-- Estrategias de procura de materiales (ver policies/estrategias-procura.md)
-- ======================================================================

-- C. Especificado por el proyecto: identificación exacta, cantidad con desperdicio, ruta de procura
create table especificaciones_material (
  material_id uuid primary key references materiales_presupuesto(id) on delete cascade,
  marca text, modelo text, codigo_fabricante text, acabado text,
  lote_unico boolean default false,                          -- tono o calibre: comprar todo del mismo lote
  proyectista text, fuente_especificacion text,
  unidad_empaque numeric default 1 check (unidad_empaque > 0),
  factor_desperdicio numeric check (factor_desperdicio >= 0),   -- 0.05 = 5%; null = pendiente (P16)
  desperdicio_fuente text, desperdicio_validado_por text,
  reposicion_cantidad numeric default 0 check (reposicion_cantidad >= 0),
  fecha_requerida_obra date
);
create table equivalencias_aprobadas (                      -- P19: solo con aprobación documentada del proyectista
  id uuid primary key default gen_random_uuid(),
  material_id uuid references materiales_presupuesto(id) on delete cascade,
  marca text, modelo text, codigo_fabricante text,
  aprobada_por text not null, aprobada_en timestamptz not null, evidencia text
);
create view v_cantidad_compra as                            -- la cantidad sale de aquí, no del LLM
select e.material_id, m.descripcion, m.unidad, m.metrado as metrado_neto,
       e.factor_desperdicio, e.unidad_empaque, e.reposicion_cantidad,
       case when e.factor_desperdicio is not null and e.unidad_empaque > 0 then
         ceil((m.metrado * (1 + e.factor_desperdicio) + coalesce(e.reposicion_cantidad, 0)) / e.unidad_empaque) * e.unidad_empaque
       end as cantidad_compra
from especificaciones_material e join materiales_presupuesto m on m.id = e.material_id;

create table procura_etapas (                               -- tiempo de procura completo
  id uuid primary key default gen_random_uuid(),
  material_id uuid references materiales_presupuesto(id) on delete cascade,
  orden int not null,
  etapa text not null,     -- aprobacion_muestras | decision_oc | fabricacion | transito | nacionalizacion | transporte_obra | recepcion | colchon | otra
  dias int not null check (dias >= 0),
  en_ruta_critica boolean default true,                     -- false si corre en paralelo a otra etapa
  fuente text, confirmado_por text
);
create view v_procura_critica as                            -- fecha límite de decisión, hacia atrás desde la obra (P17)
select e.material_id, e.fecha_requerida_obra,
       coalesce(sum(p.dias) filter (where p.en_ruta_critica), 0)::int as dias_procura,
       e.fecha_requerida_obra - coalesce(sum(p.dias) filter (where p.en_ruta_critica), 0)::int as fecha_limite_decision,
       (e.fecha_requerida_obra - coalesce(sum(p.dias) filter (where p.en_ruta_critica), 0)::int) - current_date as dias_holgura
from especificaciones_material e left join procura_etapas p on p.material_id = e.material_id
group by e.material_id, e.fecha_requerida_obra;

create table cartillas_material (                           -- tarjeta kanban: sale a obra con el material
  id uuid primary key default gen_random_uuid(),
  material_id uuid references materiales_presupuesto(id) on delete cascade,
  version int default 1,
  acciones_que_anulan_garantia text[], condiciones_garantia text,
  almacenaje_manipulacion text, instalacion_puntos_clave text, mantenimiento text, reclamo_contacto_plazo text,
  fuentes jsonb,                                            -- [{doc, pagina}] de cada indicación; sin fuente = pendiente
  verificada_por text, verificada_en timestamptz,           -- una persona (residente o supervisor)
  entregada_a_obra_en timestamptz, recibida_por text,
  check (entregada_a_obra_en is null or (verificada_por is not null and fuentes is not null))   -- P18
);

-- B. Acuerdo comercial: plan de demanda, crédito, acuerdo marco y seguimiento
create table plan_demanda (
  id uuid primary key default gen_random_uuid(),
  familia text not null, unidad text not null,              -- p. ej. acero corrugado, concreto, cemento
  proyecto_id uuid references proyectos(id),                -- null = consolidado de la empresa
  periodo date not null,                                    -- primer día del mes
  escenario text not null check (escenario in ('bajo','base','alto')),
  cantidad numeric not null check (cantidad >= 0),
  probabilidad numeric check (probabilidad between 0 and 1),
  supuestos text, version int not null default 1, vigente boolean default true,
  creado_por text, creado_en timestamptz default now()
);
create index on plan_demanda (familia, periodo, escenario) where vigente;

create table lineas_credito (                               -- confidencial: lo carga finanzas o tesorería
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid references proveedores(id),
  moneda text default 'PEN',
  monto_aprobado numeric not null, saldo_utilizado numeric not null default 0,   -- comprometido + facturado pendiente
  fecha_corte date not null, plazo_pago_dias int,
  vigente_desde date, vigente_hasta date, condiciones text, fuente text, actualizado_por text
);
create view v_credito_disponible as                         -- último corte por proveedor y moneda (P14)
select distinct on (proveedor_id, moneda)
       proveedor_id, moneda, monto_aprobado, saldo_utilizado,
       monto_aprobado - saldo_utilizado as disponible, fecha_corte, plazo_pago_dias, vigente_hasta
from lineas_credito
order by proveedor_id, moneda, fecha_corte desc;

create table acuerdos_marco (                               -- B (acuerdo anual) y D (suministro tras subasta)
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid references proveedores(id),
  estrategia_procura estrategia_procura not null check (estrategia_procura in ('acuerdo_comercial','subasta_inversa')),
  familia text not null, unidad text,
  vigente_desde date not null, vigente_hasta date not null,
  volumen_minimo numeric, volumen_maximo numeric,           -- banda acordada
  modalidad_precio text check (modalidad_precio in ('fijo','indexado','lista')), formula_reajuste text,
  cond_pago text, descuentos jsonb, logistica text, penalidades text,
  decision_record_id uuid references decision_records(id),
  estado text default 'VIGENTE'
);
create table acuerdo_marco_items (
  acuerdo_id uuid references acuerdos_marco(id) on delete cascade,
  item text not null, unidad text, precio_unit numeric not null,
  moneda text default 'PEN', igv_incluido boolean,
  primary key (acuerdo_id, item)
);
create table consumos_acuerdo (                             -- pedidos o entregas contra el acuerdo (logística o ERP)
  id uuid primary key default gen_random_uuid(),
  acuerdo_id uuid references acuerdos_marco(id) on delete cascade,
  proyecto_id uuid references proyectos(id),
  fecha date not null, item text, cantidad numeric not null, precio_unit numeric
);
create view v_consumo_vs_acuerdo as                         -- P15
select a.id as acuerdo_id, a.familia, a.volumen_minimo, a.volumen_maximo,
       coalesce(sum(c.cantidad), 0) as consumido,
       a.vigente_hasta - current_date as dias_restantes,
       case when a.volumen_maximo > 0 then round(coalesce(sum(c.cantidad), 0) / a.volumen_maximo, 3) end as uso_del_maximo
from acuerdos_marco a left join consumos_acuerdo c on c.acuerdo_id = a.id
group by a.id;

-- D. Subasta inversa: el sistema prepara y analiza; la conduce una persona o una plataforma externa
create table subastas_inversas (
  id uuid primary key default gen_random_uuid(),
  paquete_id uuid references paquetes(id),
  estado text default 'PREPARACION' check (estado in ('PREPARACION','APROBADA','EJECUTADA','ANALIZADA')),
  precio_referencia_total numeric, techo_total numeric,     -- desde v_mejor_precio_historico
  reglas jsonb,                                             -- tipo, duración, decremento mínimo, criterio de adjudicación, condiciones mínimas
  reglas_aprobadas_por text, reglas_aprobadas_en timestamptz,
  plataforma text, conducida_por text, inicio timestamptz, fin timestamptz,
  check (estado = 'PREPARACION' or (reglas_aprobadas_por is not null and precio_referencia_total is not null))   -- P21
);
create table subasta_invitados (
  subasta_id uuid references subastas_inversas(id) on delete cascade,
  proveedor_id uuid references proveedores(id),
  homologado boolean default false,
  primary key (subasta_id, proveedor_id)
);
create table subasta_ofertas (
  id uuid primary key default gen_random_uuid(),
  subasta_id uuid references subastas_inversas(id) on delete cascade,
  proveedor_id uuid references proveedores(id),
  ronda int, monto_total numeric not null, registrada_en timestamptz default now(),
  ingreso_id uuid references ingresos(id),                  -- exportación de la plataforma, pasada por el guardián
  alerta text                                               -- p. ej. P20
);

create table log_seguridad (
  id uuid primary key default gen_random_uuid(),
  ingreso_id uuid references ingresos(id), proveedor_id uuid references proveedores(id),
  tipo text, severidad severidad, evidencia text, creado_en timestamptz default now(),
  revisado_por text, liberado boolean default false
);
create table criterios_aprendidos (
  id uuid primary key default gen_random_uuid(),
  dominio text, criterio text not null, motivo text, creado_en timestamptz default now()
);

-- Seguridad: activar RLS en todas las tablas antes de dar acceso a más usuarios.

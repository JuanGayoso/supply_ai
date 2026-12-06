-- Supply AI — esquema Supabase (Postgres). Fase 1.
create type estado_homologacion as enum ('PENDIENTE','HOMOLOGADA','HOMOLOGADA_CON_OBSERVACIONES','NO_HOMOLOGADA');
create type estado_decision as enum ('BORRADOR','PENDIENTE_APROBACION','APROBADA','RECHAZADA');
create type severidad as enum ('baja','media','alta');
create type canal_ingreso as enum ('correo','anexo_correo','whatsapp','llamada_reunion','fisico','portal_otro','carga_directa');
create type nivel_confianza as enum ('verificado','declarado','no_verificado');
create type estrategia_procura as enum ('a_medida','acuerdo_comercial','especificado_proyecto','subasta_inversa','servicio_subcontrato');
create type modalidad_contratacion as enum ('concurso','directa','acuerdo_marco','subasta');   -- cómo se elige al proveedor

create table proyectos (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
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
  modalidad modalidad_contratacion,           -- concurso: varios invitados; directa: un proveedor por decisión del proyecto o de gerencia
  decision_directa_origen text check (decision_directa_origen in ('equipo_o_sistema_especifico','marca_especificada','codisenado_con_proveedor','directorio_o_gerencia')),
  decision_directa_por text, decision_directa_motivo text, decision_directa_doc text, decision_directa_en timestamptz,
  check (modalidad is distinct from 'directa'
         or (decision_directa_origen is not null and decision_directa_por is not null and decision_directa_motivo is not null
             and (decision_directa_origen = 'directorio_o_gerencia' or decision_directa_doc is not null))),   -- P32: causal + quién + motivo; las causales técnicas exigen documento
  check (modalidad is distinct from 'subasta' or estrategia_procura = 'subasta_inversa'),
  check (modalidad is distinct from 'acuerdo_marco' or estrategia_procura = 'acuerdo_comercial'),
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
  ingresado_por text not null,                -- persona que lo cargó (gestor) o 'carga_directa'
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
  kit_preparado_en timestamptz, kit_url text,               -- kit de conducción (templates/kit-conduccion-subasta.md)
  check (estado = 'PREPARACION' or (reglas_aprobadas_por is not null and precio_referencia_total is not null)),   -- P21
  check (estado in ('PREPARACION','APROBADA') or (conducida_por is not null and kit_preparado_en is not null))    -- P25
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

-- =====================================================================
-- Flujo de crédito por proveedor (P22–P23). Lo cargan finanzas/logística en el libro compartido
-- (ver templates/libro-credito-proveedores.md); el agente analista-credito lo sincroniza aquí.
-- Confidencial: nunca se comparte con proveedores sin aprobación humana.
-- =====================================================================
create type movimiento_credito as enum ('consumo','liberacion');

create table parametros_credito (
  clave text primary key, valor numeric not null, descripcion text
);
insert into parametros_credito values
  ('umbral_alerta', 0.85, 'Fracción de uso de la línea que dispara alerta RIESGO; también margen de seguridad al recomendar incremento');

create table credito_flujo (                                 -- consumo y liberación de la línea, por proyecto y mes
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid not null references proveedores(id),
  proyecto_id uuid references proyectos(id),
  moneda text not null default 'PEN',
  mes date not null check (mes = date_trunc('month', mes)::date),   -- primer día del mes
  movimiento movimiento_credito not null,
  monto numeric not null check (monto > 0),
  estado text not null default 'PROYECTADO'
    check (estado in ('PROPUESTO','PROYECTADO','COMPROMETIDO','CERRADO','ANULADO')),
  concepto text, fuente text, actualizado_por text, actualizado_en timestamptz default now()
);
-- PROPUESTO = proyecto en evaluación que aún no entra; permite ver el efecto antes de aprobarlo.
create index on credito_flujo (proveedor_id, moneda, mes);

create view v_credito_proyeccion as                          -- utilizado/disponible proyectado por mes
with base as (select * from v_credito_disponible),
meses as (
  select b.proveedor_id, b.moneda, b.monto_aprobado, b.saldo_utilizado,
         generate_series(
           (date_trunc('month', b.fecha_corte) + interval '1 month')::date,
           greatest((date_trunc('month', b.fecha_corte) + interval '11 months')::date,
                    coalesce((select max(f.mes) from credito_flujo f
                              where f.proveedor_id = b.proveedor_id and f.moneda = b.moneda), date '1900-01-01')),
           interval '1 month')::date as mes
  from base b
),
mov as (
  select proveedor_id, moneda, mes,
    sum(case movimiento when 'consumo' then monto else -monto end) as neto,
    sum(case movimiento when 'consumo' then monto else -monto end) filter (where estado <> 'PROPUESTO') as neto_sin_propuestos,
    coalesce(sum(monto) filter (where movimiento = 'consumo'), 0)    as consumo,
    coalesce(sum(monto) filter (where movimiento = 'liberacion'), 0) as liberacion
  from credito_flujo where estado <> 'ANULADO'
  group by proveedor_id, moneda, mes
),
acum as (
  select m.proveedor_id, m.moneda, m.mes, m.monto_aprobado,
         coalesce(x.consumo, 0) as consumo, coalesce(x.liberacion, 0) as liberacion,
         m.saldo_utilizado + sum(coalesce(x.neto, 0)) over w as utilizado_proyectado,
         m.saldo_utilizado + sum(coalesce(x.neto_sin_propuestos, 0)) over w as utilizado_sin_propuestos
  from meses m left join mov x using (proveedor_id, moneda, mes)
  window w as (partition by m.proveedor_id, m.moneda order by m.mes)
)
select proveedor_id, moneda, mes, monto_aprobado, consumo, liberacion,
       utilizado_proyectado, monto_aprobado - utilizado_proyectado as disponible_proyectado,
       greatest(0, utilizado_proyectado - monto_aprobado) as exceso,
       greatest(0, utilizado_sin_propuestos - monto_aprobado) as exceso_sin_propuestos,
       case when monto_aprobado > 0 then utilizado_proyectado / monto_aprobado end as uso_pct
from acum;

create view v_alertas_credito as                             -- una fila por proveedor/moneda con riesgo o exceso
with u as (select valor from parametros_credito where clave = 'umbral_alerta'),
p as (
  select v.*, (select valor from u) as umbral from v_credito_proyeccion v
),
r as (
  select proveedor_id, moneda, max(monto_aprobado) as monto_aprobado, max(umbral) as umbral,
    min(mes) filter (where exceso > 0)  as primer_mes_exceso,
    min(mes) filter (where uso_pct >= umbral) as primer_mes_riesgo,
    max(exceso) as exceso_maximo, max(exceso_sin_propuestos) as exceso_maximo_sin_propuestos,
    max(utilizado_proyectado) as utilizado_pico, max(uso_pct) as uso_maximo
  from p group by proveedor_id, moneda
)
select r.proveedor_id, r.moneda, r.monto_aprobado, r.primer_mes_riesgo, r.primer_mes_exceso,
       r.exceso_maximo,
       (select p2.mes from p p2 where p2.proveedor_id = r.proveedor_id and p2.moneda = r.moneda
         order by p2.exceso desc, p2.mes limit 1) as mes_pico,
       -- línea mínima para no exceder, y línea recomendada para mantener el margen del umbral
       r.exceso_maximo as incremento_minimo,
       greatest(0, ceil((r.utilizado_pico / r.umbral - r.monto_aprobado) / 1000) * 1000) as incremento_recomendado,
       (select min(p3.mes) from p p3 where p3.proveedor_id = r.proveedor_id and p3.moneda = r.moneda
          and p3.exceso = 0 and p3.mes > r.primer_mes_exceso) as mes_recuperacion,
       (select f.proyecto_id from credito_flujo f
         where f.proveedor_id = r.proveedor_id and f.moneda = r.moneda and f.mes = r.primer_mes_exceso
           and f.movimiento = 'consumo' and f.estado <> 'ANULADO'
         order by f.monto desc limit 1) as proyecto_detonante,
       (r.exceso_maximo > 0 and r.exceso_maximo_sin_propuestos = 0) as excede_solo_por_propuestos,
       case when r.exceso_maximo > 0 then 'EXCEDIDA' else 'RIESGO' end as nivel
from r
where r.exceso_maximo > 0 or r.uso_maximo >= r.umbral;

-- =====================================================================
-- Pedido desde el modelo BIM (P26–P29). El modelo entrega un BOM en hoja de cálculo
-- (templates/bom-logistico.xlsx); coordinador-bim-logistico lo recibe, depura, codifica y valida.
-- Sin conexión directa a Revit: cada reprogramación llega como una nueva versión de la hoja.
-- =====================================================================
create table catalogo_materiales_estandar (                  -- evita ambigüedad semántica: un código, una descripción
  codigo text primary key check (codigo ~ '^[0-9]{2} [0-9]{2} [0-9]{2}(\.[0-9]{2})?$'),   -- MasterFormat, p. ej. '03 30 00'
  descripcion_estandar text not null,
  unidad_estandar text not null,
  merma_historica_pct numeric check (merma_historica_pct >= 0 and merma_historica_pct <= 1),   -- 0.05 = 5 %
  merma_fuente text,                                         -- de dónde sale el estándar histórico
  aprobado_por text, aprobado_en timestamptz default now()   -- alta de códigos nuevos: la aprueba una persona
);

create table bim_parametros_estandar (                       -- parámetros que el modelo debe llevar para generar el BOM
  parametro text primary key, descripcion text not null, obligatorio boolean not null default true
);
-- Obligatorios mínimos: lo que solo el modelo sabe. Descripción, unidad y merma salen del catálogo.
insert into bim_parametros_estandar(parametro, descripcion, obligatorio) values
  ('id_modelo','Identificador estable del elemento o tipo en el modelo',true),
  ('codigo_masterformat','Código estándar de clasificación (MasterFormat)',true),
  ('descripcion_estandar','Descripción estándar según el catálogo',false),
  ('unidad','Unidad de medida del pedido',false),
  ('cantidad_neta','Cantidad neta cuantificada por el modelo, sin merma',true),
  ('merma_pct','Porcentaje de merma o desperdicio propuesto',false),
  ('merma_origen','Si la merma es propia del proyecto o estándar histórico',false),
  ('canal_abastecimiento','Procura, subcontratista o cliente',true),
  ('fecha_requerida_obra','Primera fecha en que la obra necesita el material',true),
  ('partida_cronograma','Vínculo a la partida del cronograma maestro',false),
  ('modalidad_entrega','Entrega única o periódica',false),
  ('marca_modelo','Marca y modelo cuando el proyectista los fija',false),
  ('proveedor_sugerido','Proveedor nombrado en la especificación',false),
  ('doc_especificacion','Nombre del archivo de especificación en el CDE',false),
  ('empaque','Tipo de empaque o consolidación y unidades por empaque',false),
  ('ritmo_entrega','Frecuencia y cantidad por entrega si la entrega es periódica',false);

create table bim_revision_bep (                              -- ¿el BEP/IPR del proyecto exige cada parámetro?
  proyecto_id uuid references proyectos(id) on delete cascade,
  parametro text references bim_parametros_estandar(parametro),
  definido boolean not null default false,
  referencia text,                                           -- documento y sección donde se define
  observacion text, revisado_por text, revisado_en timestamptz default now(),
  primary key (proyecto_id, parametro)
);
create view v_bim_faltantes as                               -- parámetros obligatorios que el BEP/IPR no define (P29)
select p.id as proyecto_id, e.parametro, e.descripcion, r.observacion
from proyectos p cross join bim_parametros_estandar e
left join bim_revision_bep r on r.proyecto_id = p.id and r.parametro = e.parametro
where e.obligatorio and coalesce(r.definido, false) = false;

create table bom_versiones (
  id uuid primary key default gen_random_uuid(),
  proyecto_id uuid not null references proyectos(id),
  version int not null,
  archivo text not null, ruta_cde text,                      -- nombre y ubicación en el repositorio del proyecto
  origen_modelo text,                                        -- archivo y fecha del modelo del que sale
  emitido_por text, recibido_en timestamptz default now(),
  motivo_cambio text,                                        -- obligatorio desde la versión 2 (reprogramación o cambio de diseño)
  estado text not null default 'RECIBIDA'
    check (estado in ('RECIBIDA','VALIDADA','VIGENTE','REEMPLAZADA','RECHAZADA')),
  validada_por text, validada_en timestamptz,
  unique (proyecto_id, version),
  check (version = 1 or motivo_cambio is not null)
);
create table bom_items (
  id uuid primary key default gen_random_uuid(),
  version_id uuid not null references bom_versiones(id) on delete cascade,
  id_modelo text not null,                                   -- identificador estable entre versiones
  nombre_en_modelo text, zona text,
  codigo_masterformat text, descripcion_estandar text,
  unidad text, cantidad_neta numeric check (cantidad_neta >= 0),
  merma_pct numeric check (merma_pct >= 0 and merma_pct <= 1),
  merma_origen text check (merma_origen in ('proyecto','historico')),
  merma_validada_por text,                                   -- P16: la merma la valida una persona
  canal_abastecimiento text not null check (canal_abastecimiento in ('procura','subcontratista','cliente')),
  responsable_abastecimiento text,                           -- subcontratista o cliente cuando no va a procura
  proveedor_sugerido text, marca text, modelo text,
  doc_especificacion text, ruta_cde text,
  empaque_tipo text check (empaque_tipo in ('ninguno','pallet','caja','rollo','bobina','granel','otro')),
  unidades_por_empaque numeric check (unidades_por_empaque > 0), nota_empaque text,
  partida_cronograma text, fecha_requerida_obra date,
  modalidad_entrega text check (modalidad_entrega in ('unica','periodica')),
  frecuencia_entrega text check (frecuencia_entrega in ('semanal','quincenal','mensual','otra')),
  cantidad_por_entrega numeric check (cantidad_por_entrega > 0),
  observaciones text,
  unique (version_id, id_modelo)
);
alter table materiales_presupuesto add column bom_item_id uuid references bom_items(id);

create view v_bom_pendientes as                              -- qué le falta a cada ítem para validarse (P26: incluye el código del catálogo)
select i.version_id, i.id as item_id, i.id_modelo, f.faltantes
from bom_items i
left join catalogo_materiales_estandar c on c.codigo = i.codigo_masterformat
cross join lateral (
  select array_remove(array[
    case when i.canal_abastecimiento = 'procura' and i.codigo_masterformat is null then 'codigo_masterformat' end,
    case when i.canal_abastecimiento = 'procura' and i.codigo_masterformat is not null and c.codigo is null then 'codigo_no_catalogado' end,
    case when i.canal_abastecimiento = 'procura' and coalesce(i.cantidad_neta, 0) <= 0 then 'cantidad_neta' end,
    case when i.canal_abastecimiento = 'procura' and i.fecha_requerida_obra is null then 'fecha_requerida_obra' end,
    case when i.canal_abastecimiento = 'procura' and i.merma_pct is null then 'merma_pct' end,   -- se completa sola desde el catálogo; falta solo si el catálogo no la tiene
    case when i.modalidad_entrega = 'periodica' and (i.frecuencia_entrega is null or i.cantidad_por_entrega is null) then 'ritmo_entrega' end,
    case when i.canal_abastecimiento <> 'procura' and i.responsable_abastecimiento is null then 'responsable_abastecimiento' end
  ], null) as faltantes
) f
where cardinality(f.faltantes) > 0;

create function fn_bom_completar() returns trigger as $$      -- toma del catálogo lo que el equipo BIM no tiene que digitar
declare c record;
begin
  select * into c from catalogo_materiales_estandar where codigo = new.codigo_masterformat;
  if found then
    new.descripcion_estandar := coalesce(new.descripcion_estandar, c.descripcion_estandar);
    new.unidad := coalesce(new.unidad, c.unidad_estandar);
    if new.merma_pct is null and c.merma_historica_pct is not null then
      new.merma_pct := c.merma_historica_pct; new.merma_origen := 'historico';
    end if;
  end if;
  new.modalidad_entrega := coalesce(new.modalidad_entrega, 'unica');
  return new;
end $$ language plpgsql;
create trigger trg_bom_completar before insert or update on bom_items
  for each row execute function fn_bom_completar();

create function fn_bom_validar() returns trigger as $$        -- P26: no se valida un BOM incompleto
declare n int;
begin
  if new.estado in ('VALIDADA','VIGENTE') and (tg_op = 'INSERT' or old.estado not in ('VALIDADA','VIGENTE')) then
    select count(*) into n from v_bom_pendientes where version_id = new.id;
    if n > 0 then
      raise exception 'P26: la versión % del BOM tiene % ítems incompletos o con código no catalogado (ver v_bom_pendientes)', new.version, n;
    end if;
    if new.validada_por is null then
      raise exception 'P26: validar un BOM requiere validada_por (persona)';
    end if;
    update bom_versiones set estado = 'REEMPLAZADA'
      where proyecto_id = new.proyecto_id and id <> new.id and estado in ('VALIDADA','VIGENTE');
  end if;
  return new;
end $$ language plpgsql;
create trigger trg_bom_validar before update on bom_versiones
  for each row execute function fn_bom_validar();

create view v_bom_cambios as                                 -- diferencias entre una versión y la anterior (P28)
with par as (
  select v.id as version_nueva, v.proyecto_id,
         (select a.id from bom_versiones a where a.proyecto_id = v.proyecto_id and a.version < v.version
          order by a.version desc limit 1) as version_anterior
  from bom_versiones v
)
select p.proyecto_id, p.version_nueva, p.version_anterior, x.id_modelo,
       case when x.a_id is null then 'NUEVO' when x.n_id is null then 'ELIMINADO'
            when x.n_cant is distinct from x.a_cant then 'CANTIDAD'
            when (x.n_partida, x.n_fecha, x.n_modal, x.n_frec, x.n_cxe) is distinct from (x.a_partida, x.a_fecha, x.a_modal, x.a_frec, x.a_cxe) then 'CRONOGRAMA'
            when (x.n_marca, x.n_modelo, x.n_codigo) is distinct from (x.a_marca, x.a_modelo, x.a_codigo) then 'ESPECIFICACION'
            else 'CANAL' end as tipo_cambio,
       x.a_cant as cantidad_anterior, x.n_cant as cantidad_nueva,
       coalesce(x.n_cant, 0) - coalesce(x.a_cant, 0) as delta,
       x.a_fecha as fecha_anterior, x.n_fecha as fecha_nueva,
       exists (select 1 from materiales_presupuesto m join paquete_items pi on pi.material_id = m.id
               where m.bom_item_id = coalesce(x.a_id, x.n_id)) as en_procura       -- P28: ya está en un paquete
from par p
cross join lateral (
  select coalesce(n.id_modelo, a.id_modelo) as id_modelo, n.id as n_id, a.id as a_id,
         n.cantidad_neta as n_cant, a.cantidad_neta as a_cant,
         n.partida_cronograma as n_partida, a.partida_cronograma as a_partida,
         n.fecha_requerida_obra as n_fecha, a.fecha_requerida_obra as a_fecha,
         n.modalidad_entrega as n_modal, a.modalidad_entrega as a_modal,
         n.frecuencia_entrega as n_frec, a.frecuencia_entrega as a_frec,
         n.cantidad_por_entrega as n_cxe, a.cantidad_por_entrega as a_cxe,
         n.marca as n_marca, a.marca as a_marca, n.modelo as n_modelo, a.modelo as a_modelo,
         n.codigo_masterformat as n_codigo, a.codigo_masterformat as a_codigo,
         n.canal_abastecimiento as n_canal, a.canal_abastecimiento as a_canal
  from (select * from bom_items where version_id = p.version_nueva) n
  full join (select * from bom_items where version_id = p.version_anterior) a on a.id_modelo = n.id_modelo
) x
where p.version_anterior is not null
  and (x.a_id is null or x.n_id is null
       or (x.n_cant, x.n_partida, x.n_fecha, x.n_modal, x.n_frec, x.n_cxe, x.n_marca, x.n_modelo, x.n_codigo, x.n_canal)
          is distinct from
          (x.a_cant, x.a_partida, x.a_fecha, x.a_modal, x.a_frec, x.a_cxe, x.a_marca, x.a_modelo, x.a_codigo, x.a_canal));

-- =====================================================================
-- Selección de proveedores por paquete (P30–P31). Entre el paquete y el RFQ hay una decisión humana:
-- quién recibe el requerimiento. analista-sourcing propone con evidencia; la persona decide la lista;
-- gestor-cotizaciones solo crea borradores para los invitados aprobados.
-- =====================================================================
alter table proveedores
  add column homologado boolean default false, add column homologado_por text, add column homologado_en timestamptz,
  add column zonas_cobertura text[];                          -- ciudades o regiones donde entrega o atiende

create table proveedor_familias (                              -- qué códigos MasterFormat suministra (prefijos: '09', '09 30', '09 30 13')
  proveedor_id uuid references proveedores(id) on delete cascade,
  codigo_prefijo text check (codigo_prefijo ~ '^[0-9]{2}( [0-9]{2}){0,2}$'),
  primary key (proveedor_id, codigo_prefijo)
);
create table proveedor_autorizaciones (                        -- distribuidor autorizado de una marca: protege la garantía
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid not null references proveedores(id) on delete cascade,
  marca text not null,
  tipo text not null check (tipo in ('fabricante','distribuidor_autorizado','representante')),
  territorio text, vigente_hasta date,
  evidencia text not null,                                     -- carta o certificado (nombre de archivo en el CDE)
  verificado_por text, verificado_en timestamptz
);

create table paquete_invitados (
  paquete_id uuid references paquetes(id) on delete cascade,
  proveedor_id uuid references proveedores(id),
  origen text not null check (origen in ('directorio','historial','prospeccion','sugerido_agente','indicado_por_persona')),
  motivo text,                                                 -- por qué se propone o se incluye
  estado text not null default 'PROPUESTO' check (estado in ('PROPUESTO','APROBADO','EXCLUIDO')),
  excepcion_motivo text,                                       -- P31: invitar sin autorización de marca, con motivo
  aprobado_por text, aprobado_en timestamptz,
  observacion text,
  primary key (paquete_id, proveedor_id),
  check (estado = 'PROPUESTO' or aprobado_por is not null)     -- aprobar o excluir lo hace una persona
);

create function fn_invitado_aprobable() returns trigger as $$   -- P07, P31
declare pr record; e estrategia_procura; faltantes text; m modalidad_contratacion;
begin
  select modalidad into m from paquetes where id = new.paquete_id;
  if m = 'directa' then                                         -- P33: adjudicación directa = un solo proveedor, indicado por la persona
    if new.origen <> 'indicado_por_persona' then
      raise exception 'P33: en una adjudicación directa el proveedor lo indica la persona (origen indicado_por_persona)';
    end if;
    if new.estado = 'APROBADO' and exists (select 1 from paquete_invitados x
        where x.paquete_id = new.paquete_id and x.estado = 'APROBADO' and x.proveedor_id <> new.proveedor_id) then
      raise exception 'P33: una adjudicación directa admite un solo proveedor aprobado';
    end if;
  end if;
  if new.estado <> 'APROBADO' then return new; end if;
  select activo, revision_seguridad, razon_social into pr from proveedores where id = new.proveedor_id;
  if not pr.activo or pr.revision_seguridad then
    raise exception 'P07: % está inactivo o congelado por alerta de seguridad; no puede aprobarse como invitado', pr.razon_social;
  end if;
  select estrategia_procura into e from paquetes where id = new.paquete_id;
  if e = 'especificado_proyecto' and new.excepcion_motivo is null then
    select string_agg(distinct s.marca, ', ') into faltantes
    from paquete_items pi join especificaciones_material s on s.material_id = pi.material_id
    where pi.paquete_id = new.paquete_id and s.marca is not null
      and not exists (select 1 from proveedor_autorizaciones a
                      where a.proveedor_id = new.proveedor_id and lower(a.marca) = lower(s.marca)
                        and (a.vigente_hasta is null or a.vigente_hasta >= current_date));
    if faltantes is not null then
      raise exception 'P31: % no tiene autorización vigente de la marca (%). Registrar la autorización o indicar excepcion_motivo', pr.razon_social, faltantes;
    end if;
  end if;
  return new;
end $$ language plpgsql;
create trigger trg_invitado_aprobable before insert or update on paquete_invitados
  for each row execute function fn_invitado_aprobable();

create function fn_modalidad_directa() returns trigger as $$   -- P33: no pasar a directa con varios invitados aprobados
begin
  if new.modalidad = 'directa' and (select count(*) from paquete_invitados where paquete_id = new.id and estado = 'APROBADO') > 1 then
    raise exception 'P33: el paquete tiene más de un invitado aprobado; una adjudicación directa admite uno solo';
  end if;
  return new;
end $$ language plpgsql;
create trigger trg_modalidad_directa before update of modalidad on paquetes
  for each row execute function fn_modalidad_directa();

create function fn_rfq_requiere_invitado() returns trigger as $$   -- P30: el RFQ solo va a invitados aprobados
declare pq uuid; ap text;
begin
  select paquete_id, aprobado_por into pq, ap from tdr where id = new.tdr_id;
  if ap is null then raise exception 'P30: el documento (TdR/RFQ) del paquete no está aprobado por una persona'; end if;
  if not exists (select 1 from paquete_invitados
                 where paquete_id = pq and proveedor_id = new.proveedor_id and estado = 'APROBADO') then
    raise exception 'P30: el proveedor no figura como invitado aprobado del paquete; no se registra el envío del RFQ';
  end if;
  return new;
end $$ language plpgsql;
create trigger trg_rfq_requiere_invitado before insert on rfq_envios
  for each row execute function fn_rfq_requiere_invitado();

create view v_panel_candidatos as                              -- sugerencias desde el directorio, para que la persona decida
with codigos as (
  select pi.paquete_id, m.id as material_id, b.codigo_masterformat as codigo
  from paquete_items pi
  join materiales_presupuesto m on m.id = pi.material_id
  join bom_items b on b.id = m.bom_item_id
  where b.codigo_masterformat is not null
)
select c.paquete_id, f.proveedor_id, p.razon_social, p.ubicacion, p.zonas_cobertura, p.homologado,
       count(distinct c.material_id) as items_cubiertos,
       (select count(*) from paquete_items x where x.paquete_id = c.paquete_id) as items_total,
       ev.evaluaciones, ev.otif_promedio
from codigos c
join proveedor_familias f on c.codigo like f.codigo_prefijo || '%'
join proveedores p on p.id = f.proveedor_id and p.activo and not p.revision_seguridad
left join lateral (select count(*) as evaluaciones, round(avg(e.otif), 3) as otif_promedio
                   from evaluaciones_proveedor e where e.proveedor_id = p.id) ev on true
group by c.paquete_id, f.proveedor_id, p.razon_social, p.ubicacion, p.zonas_cobertura, p.homologado, ev.evaluaciones, ev.otif_promedio;

create view v_invitado_alertas as                              -- advertencias sobre cada propuesto; la decisión es de la persona
select i.paquete_id, i.proveedor_id,
  array_remove(array[
    case when not p.homologado then 'no_homologado' end,
    case when p.revision_seguridad then 'congelado_por_seguridad' end,
    case when not p.activo then 'inactivo' end,
    case when not exists (select 1 from contactos c where c.proveedor_id = p.id and c.verificado) then 'sin_contacto_verificado' end,
    case when exists (select 1 from v_alertas_credito a where a.proveedor_id = p.id and a.nivel = 'EXCEDIDA')
         then 'linea_de_credito_excedida (interno)' end,
    (select 'sin_autorizacion_de_marca: ' || string_agg(distinct s.marca, ', ')
       from paquete_items pi join especificaciones_material s on s.material_id = pi.material_id
      where pi.paquete_id = i.paquete_id and s.marca is not null
        and not exists (select 1 from proveedor_autorizaciones a
                        where a.proveedor_id = p.id and lower(a.marca) = lower(s.marca)
                          and (a.vigente_hasta is null or a.vigente_hasta >= current_date))
      having count(*) > 0)
  ], null) as alertas
from paquete_invitados i join proveedores p on p.id = i.proveedor_id;

-- =====================================================================
-- Simplificación: rutas por valor y criticidad, parámetros de la empresa,
-- preaprobación de proveedores por familia, seguimiento de pedidos y look-ahead
-- =====================================================================

create table parametros_politica (                              -- los fija la empresa; nulo = aún sin definir
  clave text primary key, valor numeric, unidad text, descripcion text,
  definido_por text, definido_en timestamptz
);
insert into parametros_politica(clave, valor, unidad, descripcion, definido_por, definido_en) values
  ('umbral_ruta_ligera_pen',   null, 'PEN',   'Monto máximo de un pedido contra acuerdo marco para ir por ruta ligera', null, null),
  ('umbral_ruta_completa_pen', null, 'PEN',   'Monto desde el cual un paquete va por ruta completa (CBA, Decision Record completo)', null, null),
  ('umbral_aprobacion_pen',    null, 'PEN',   'Monto desde el cual aprueba una jefatura o gerencia y no logística', null, null),
  ('holgura_minima_dias',      null, 'días',  'Holgura mínima antes de la fecha límite de decisión para alertar (P17)', null, null),
  ('vigencia_preaprobacion_meses', 6, 'meses', 'Vigencia de la preaprobación de un proveedor por familia (valor inicial propuesto)', 'propuesta inicial', now());

create view v_parametros_pendientes as
select clave, descripcion from parametros_politica where valor is null;

create type ruta_compra as enum ('ligera','estandar','completa');
alter table paquetes add column ruta ruta_compra;                -- la propone planner-procura y la valida logística
alter table paquetes add column acuerdo_marco_id uuid references acuerdos_marco(id);
alter table paquetes add constraint ck_ruta_ligera check (ruta is distinct from 'ligera' or acuerdo_marco_id is not null);

create view v_ruta_sugerida as                                   -- propuesta: la persona confirma
select q.id as paquete_id, q.codigo, q.estrategia_procura, q.modalidad, q.monto_presupuestado,
  case
    when q.modalidad = 'directa' then 'completa'
    when q.acuerdo_marco_id is not null
         and (q.monto_presupuestado is null or lig.valor is null or q.monto_presupuestado <= lig.valor) then 'ligera'
    when q.estrategia_procura in ('especificado_proyecto','a_medida') then 'completa'
    when com.valor is not null and q.monto_presupuestado >= com.valor then 'completa'
    else 'estandar'
  end::ruta_compra as ruta_sugerida
from paquetes q
left join parametros_politica lig on lig.clave = 'umbral_ruta_ligera_pen'
left join parametros_politica com on com.clave = 'umbral_ruta_completa_pen';

-- Estrategia por defecto desde el código MasterFormat: planner-procura solo revisa excepciones
alter table catalogo_materiales_estandar add column estrategia_default estrategia_procura;

create function fn_aplicar_estrategia_default(p_proyecto uuid) returns int as $$
declare n int;
begin
  update materiales_presupuesto m
     set estrategia_procura = c.estrategia_default,
         estrategia_justificacion = 'Por defecto del catálogo (' || c.codigo || '); pendiente de revisión de excepciones'
    from bom_items b join catalogo_materiales_estandar c on c.codigo = b.codigo_masterformat
   where m.bom_item_id = b.id and m.proyecto_id = p_proyecto
     and m.estrategia_procura is null and c.estrategia_default is not null;
  get diagnostics n = row_count;
  return n;
end $$ language plpgsql;

-- Preaprobación de proveedores por familia: logística aprueba una vez, el paquete solo agrega o quita
alter table proveedor_familias
  add column preaprobado_por text, add column preaprobado_en date, add column preaprobado_hasta date;
create function fn_preaprobacion_vigencia() returns trigger as $$
begin
  if new.preaprobado_por is not null then
    new.preaprobado_en := coalesce(new.preaprobado_en, current_date);
    new.preaprobado_hasta := coalesce(new.preaprobado_hasta,
      (new.preaprobado_en + ((select valor from parametros_politica where clave = 'vigencia_preaprobacion_meses') * interval '1 month'))::date);
  end if;
  return new;
end $$ language plpgsql;
create trigger trg_preaprobacion_vigencia before insert or update on proveedor_familias
  for each row execute function fn_preaprobacion_vigencia();

create function fn_aplicar_preaprobados(p_paquete uuid) returns int as $$   -- propone como APROBADOS a los preaprobados que cubren todo el paquete
declare r record; n int := 0; m modalidad_contratacion;
begin
  select modalidad into m from paquetes where id = p_paquete;
  if m = 'directa' then return 0; end if;                          -- P33: la directa no usa panel
  for r in
    with codigos as (
      select pi.material_id, b.codigo_masterformat as codigo
      from paquete_items pi join materiales_presupuesto mp on mp.id = pi.material_id
      join bom_items b on b.id = mp.bom_item_id
      where pi.paquete_id = p_paquete and b.codigo_masterformat is not null
    ), cob as (
      select c.material_id, f.proveedor_id, f.preaprobado_por
      from codigos c join proveedor_familias f on c.codigo like f.codigo_prefijo || '%'
      where f.preaprobado_por is not null and f.preaprobado_hasta >= current_date
    )
    select cob.proveedor_id, min(cob.preaprobado_por) as por
    from cob join proveedores p on p.id = cob.proveedor_id and p.activo and not p.revision_seguridad
    group by cob.proveedor_id
    having count(distinct cob.material_id) = (select count(*) from paquete_items where paquete_id = p_paquete)
  loop
    begin
      insert into paquete_invitados(paquete_id, proveedor_id, origen, motivo, estado, aprobado_por, aprobado_en)
        values (p_paquete, r.proveedor_id, 'directorio', 'Preaprobado por familia', 'APROBADO', r.por, now())
        on conflict do nothing;
      if found then n := n + 1; end if;
    exception when others then
      insert into paquete_invitados(paquete_id, proveedor_id, origen, motivo, estado)
        values (p_paquete, r.proveedor_id, 'directorio', 'Preaprobado, pero un control lo frenó: ' || sqlerrm, 'PROPUESTO')
        on conflict do nothing;
    end;
  end loop;
  return n;
end $$ language plpgsql;

-- Seguimiento del pedido emitido: la OC se emite fuera del sistema; aquí solo se registra y se vigila
create table pedidos (
  id uuid primary key default gen_random_uuid(),
  proyecto_id uuid references proyectos(id),
  paquete_id uuid references paquetes(id),
  proveedor_id uuid not null references proveedores(id),
  numero_oc text not null,
  fecha_oc date not null default current_date,
  fecha_prometida date not null,
  fecha_requerida_obra date,
  cantidad_pedida numeric not null check (cantidad_pedida > 0),
  anulado boolean not null default false,
  registrado_por text,
  unique (proveedor_id, numero_oc)
);
create table pedido_recepciones (
  id uuid primary key default gen_random_uuid(),
  pedido_id uuid not null references pedidos(id) on delete cascade,
  fecha date not null default current_date,
  cantidad numeric not null check (cantidad > 0),
  evidencia text, observacion text, registrado_por text
);

create view v_pedidos_estado as
select p.id as pedido_id, p.proyecto_id, p.paquete_id, p.proveedor_id, p.numero_oc,
       p.fecha_prometida, p.fecha_requerida_obra, p.cantidad_pedida,
       coalesce(r.recibido, 0) as cantidad_recibida, r.ultima_recepcion,
       case when p.anulado then 'ANULADO'
            when coalesce(r.recibido, 0) >= p.cantidad_pedida then 'RECIBIDO'
            when coalesce(r.recibido, 0) > 0 then 'PARCIAL'
            else 'EMITIDO' end as estado,
       (not p.anulado and coalesce(r.recibido, 0) < p.cantidad_pedida and p.fecha_prometida < current_date) as atrasado,
       (p.fecha_requerida_obra is not null and p.fecha_prometida > p.fecha_requerida_obra) as promesa_posterior_a_obra,
       p.fecha_requerida_obra - p.fecha_prometida as holgura_dias
from pedidos p
left join lateral (select sum(cantidad) as recibido, max(fecha) as ultima_recepcion
                   from pedido_recepciones x where x.pedido_id = p.id) r on true;

create view v_otif_proveedor as                                  -- entregas completas y a tiempo; alimenta la evaluación
select proveedor_id,
       count(*) as pedidos_cerrados,
       round(avg((ultima_recepcion <= fecha_prometida)::int), 3) as pct_a_tiempo,
       round(avg((cantidad_recibida >= cantidad_pedida)::int), 3) as pct_completo
from v_pedidos_estado where estado = 'RECIBIDO'
group by proveedor_id;

create view v_lookahead_materiales as                            -- qué material necesita la obra en las próximas 6 semanas y en qué va
select b.id as bom_item_id, v.proyecto_id, b.id_modelo, b.descripcion_estandar, b.cantidad_neta, b.unidad,
       b.fecha_requerida_obra, date_trunc('week', b.fecha_requerida_obra)::date as semana,
       pq.paquete_id,
       case when pq.paquete_id is null then 'SIN_PAQUETE'
            when ped.n = 0 then 'SIN_PEDIDO'
            when ped.n = ped.recibidos then 'RECIBIDO'
            when ped.atrasados > 0 then 'ATRASADO'
            else 'EN_CAMINO' end as estado
from bom_items b
join bom_versiones v on v.id = b.version_id and v.estado in ('VALIDADA','VIGENTE')
left join lateral (select pi.paquete_id from materiales_presupuesto m join paquete_items pi on pi.material_id = m.id
                   where m.bom_item_id = b.id limit 1) pq on true
left join lateral (select count(*) as n, count(*) filter (where estado = 'RECIBIDO') as recibidos,
                          count(*) filter (where atrasado) as atrasados
                   from v_pedidos_estado e where e.paquete_id = pq.paquete_id and e.estado <> 'ANULADO') ped on true
where b.canal_abastecimiento = 'procura'
  and b.fecha_requerida_obra between current_date and current_date + 42;

-- Presupuesto desde el inicio: el costo con merma y empaque contra el monto del paquete
create view v_presupuesto_paquete as
select q.id as paquete_id, q.codigo, q.monto_presupuestado,
       round(sum(c.cantidad_compra * m.precio_unit_presup), 2) as costo_estimado_con_merma,
       round(sum(c.cantidad_compra * m.precio_unit_presup) - q.monto_presupuestado, 2) as brecha,
       (sum(c.cantidad_compra * m.precio_unit_presup) > q.monto_presupuestado) as supera_presupuesto
from paquetes q
join paquete_items pi on pi.paquete_id = q.id
join materiales_presupuesto m on m.id = pi.material_id
join v_cantidad_compra c on c.material_id = m.id
where q.monto_presupuestado is not null and m.precio_unit_presup is not null
group by q.id, q.codigo, q.monto_presupuestado;

create view v_estado_paquetes as                               -- en qué etapa está cada paquete del expediente logístico
select q.id as paquete_id, q.proyecto_id, q.codigo, q.nombre, q.estrategia_procura, q.modalidad, q.ruta,
       (select count(*) from paquete_items x where x.paquete_id = q.id) as items,
       exists (select 1 from tdr t where t.paquete_id = q.id and t.aprobado_por is not null) as documento_aprobado,
       (select count(*) from paquete_invitados i where i.paquete_id = q.id and i.estado = 'APROBADO') as invitados_aprobados,
       (select count(*) from paquete_invitados i where i.paquete_id = q.id and i.estado = 'PROPUESTO') as invitados_propuestos,
       (select count(*) from rfq_envios r join tdr t on t.id = r.tdr_id where t.paquete_id = q.id) as rfq_enviados,
       (select count(*) from cotizaciones c where c.paquete_id = q.id) as cotizaciones_recibidas,
       case
         when not exists (select 1 from paquete_items x where x.paquete_id = q.id) then 'SIN_MATERIALES'
         when q.ruta = 'ligera' then 'PEDIDO_CONTRA_ACUERDO'
         when not exists (select 1 from tdr t where t.paquete_id = q.id and t.aprobado_por is not null)
              and not exists (select 1 from paquete_invitados i where i.paquete_id = q.id and i.estado = 'APROBADO')
              then 'DOCUMENTO_Y_PROVEEDORES_PENDIENTES'
         when not exists (select 1 from tdr t where t.paquete_id = q.id and t.aprobado_por is not null) then 'DOCUMENTO_PENDIENTE'
         when not exists (select 1 from paquete_invitados i where i.paquete_id = q.id and i.estado = 'APROBADO') then 'PROVEEDORES_PENDIENTES'
         when not exists (select 1 from rfq_envios r join tdr t on t.id = r.tdr_id where t.paquete_id = q.id) then 'LISTO_PARA_ENVIAR'
         when not exists (select 1 from cotizaciones c where c.paquete_id = q.id) then 'RFQ_ENVIADO'
         else 'COTIZACIONES_RECIBIDAS' end as etapa
from paquetes q;

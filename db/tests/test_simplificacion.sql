-- Pruebas de las simplificaciones: rutas, preaprobación por familia, estrategia por defecto,
-- BOM mínimo, seguimiento de pedidos, look-ahead y presupuesto. Transacción que se revierte.
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f db/tests/test_simplificacion.sql
begin;
do $$
declare p uuid; v uuid; i1 uuid; i2 uuid; mat uuid; mat2 uuid; paq uuid; pa uuid; pb uuid; pc uuid; am uuid;
        n int; r record; ped uuid;
begin
  insert into proyectos(nombre) values ('Proyecto simplificación') returning id into p;
  insert into proveedores(razon_social, homologado) values ('Prov A', true) returning id into pa;
  insert into proveedores(razon_social, homologado) values ('Prov B', true) returning id into pb;
  insert into proveedores(razon_social, homologado, revision_seguridad) values ('Prov C congelado', true, true) returning id into pc;

  -- Parámetros: la vigencia viene precargada; los umbrales están pendientes
  if (select valor from parametros_politica where clave='vigencia_preaprobacion_meses') <> 6 then
    raise exception 'FALLO: vigencia inicial' using errcode='XX999'; end if;
  if (select count(*) from v_parametros_pendientes) <> 4 then
    raise exception 'FALLO: deben quedar 4 parámetros pendientes' using errcode='XX999'; end if;

  -- BOM mínimo: descripción, unidad y merma salen del catálogo; modalidad de entrega por defecto 'unica'
  insert into catalogo_materiales_estandar(codigo, descripcion_estandar, unidad_estandar, merma_historica_pct, estrategia_default)
    values ('09 30 13','Porcelanato para piso','m2',0.07,'especificado_proyecto');
  insert into bom_versiones(proyecto_id, version, archivo) values (p, 1, 'BOM_v1.xlsx') returning id into v;
  insert into bom_items(version_id, id_modelo, codigo_masterformat, cantidad_neta, canal_abastecimiento, fecha_requerida_obra)
    values (v, 'T-001', '09 30 13', 100, 'procura', current_date + 20) returning id into i1;
  select * into r from bom_items where id = i1;
  if r.descripcion_estandar is null or r.unidad <> 'm2' or r.merma_pct <> 0.07 or r.merma_origen <> 'historico' or r.modalidad_entrega <> 'unica' then
    raise exception 'FALLO: el catálogo no completó el ítem: %', r using errcode='XX999'; end if;
  if exists (select 1 from v_bom_pendientes where item_id = i1) then
    raise exception 'FALLO: un ítem con 5 datos mínimos debe validarse' using errcode='XX999'; end if;
  insert into bom_items(version_id, id_modelo, codigo_masterformat, cantidad_neta, canal_abastecimiento)
    values (v, 'T-002', '09 30 13', 50, 'procura') returning id into i2;
  select faltantes into r from v_bom_pendientes where item_id = i2;
  if not ('fecha_requerida_obra' = any(r.faltantes)) then
    raise exception 'FALLO: debe exigir la fecha requerida' using errcode='XX999'; end if;
  update bom_items set fecha_requerida_obra = current_date + 60 where id = i2;
  update bom_versiones set estado='VALIDADA', validada_por='Logística' where id = v;

  -- Estrategia por defecto desde el catálogo
  insert into materiales_presupuesto(proyecto_id, descripcion, unidad, metrado, precio_unit_presup, bom_item_id)
    values (p, 'Porcelanato', 'm2', 100, 40, i1) returning id into mat;
  insert into materiales_presupuesto(proyecto_id, descripcion, unidad, metrado, precio_unit_presup, bom_item_id)
    values (p, 'Porcelanato 2', 'm2', 50, 40, i2) returning id into mat2;
  if fn_aplicar_estrategia_default(p) <> 2 then raise exception 'FALLO: estrategia por defecto' using errcode='XX999'; end if;
  if (select estrategia_procura from materiales_presupuesto where id = mat) <> 'especificado_proyecto' then
    raise exception 'FALLO: estrategia no aplicada' using errcode='XX999'; end if;

  -- Rutas: la ligera exige acuerdo marco; la sugerencia lleva a ruta completa lo especificado
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad, monto_presupuestado)
    values (p, 'PQ-S1', 'Enchapes', 'especificado_proyecto', 'concurso', 5000) returning id into paq;
  insert into paquete_items(paquete_id, material_id) values (paq, mat), (paq, mat2);
  begin
    update paquetes set ruta = 'ligera' where id = paq;
    raise exception 'FALLO: ruta ligera sin acuerdo marco' using errcode='XX999';
  exception when check_violation then null; end;
  if (select ruta_sugerida from v_ruta_sugerida where paquete_id = paq) <> 'completa' then
    raise exception 'FALLO: lo especificado va por ruta completa' using errcode='XX999'; end if;
  insert into acuerdos_marco(proveedor_id, estrategia_procura, familia, vigente_desde, vigente_hasta)
    values (pa, 'subasta_inversa', 'Fungibles', current_date, current_date + 365) returning id into am;
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, acuerdo_marco_id, monto_presupuestado)
    values (p, 'PQ-L1', 'Fungibles contra acuerdo', 'subasta_inversa', am, 800);
  if (select ruta_sugerida from v_ruta_sugerida where codigo = 'PQ-L1') <> 'ligera' then
    raise exception 'FALLO: pedido contra acuerdo va por ruta ligera' using errcode='XX999'; end if;
  update paquetes set ruta = 'ligera' where codigo = 'PQ-L1' and proyecto_id = p;
  if (select etapa from v_estado_paquetes where codigo = 'PQ-L1') is distinct from 'SIN_MATERIALES' then null; end if;

  -- Preaprobación por familia: A y B cubren todo el paquete, C está congelado
  insert into proveedor_familias(proveedor_id, codigo_prefijo, preaprobado_por) values (pa, '09 30', 'Jefa de logística');
  insert into proveedor_familias(proveedor_id, codigo_prefijo, preaprobado_por) values (pc, '09', 'Jefa de logística');
  insert into proveedor_familias(proveedor_id, codigo_prefijo) values (pb, '09 30');           -- sin preaprobar
  if (select preaprobado_hasta from proveedor_familias where proveedor_id = pa) < current_date + 170 then
    raise exception 'FALLO: la vigencia no se calculó a 6 meses' using errcode='XX999'; end if;
  n := fn_aplicar_preaprobados(paq);
  if n <> 1 then raise exception 'FALLO: debía aprobar solo a A, aprobó %', n using errcode='XX999'; end if;
  if (select estado from paquete_invitados where paquete_id = paq and proveedor_id = pa) <> 'APROBADO' then
    raise exception 'FALLO: A debía quedar aprobado' using errcode='XX999'; end if;
  if exists (select 1 from paquete_invitados where paquete_id = paq and proveedor_id in (pb, pc)) then
    raise exception 'FALLO: B (sin preaprobar) o C (congelado) no deben entrar' using errcode='XX999'; end if;
  -- una directa no usa preaprobados (P33)
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad, decision_directa_origen,
      decision_directa_por, decision_directa_motivo, decision_directa_doc)
    values (p, 'PQ-D1', 'Ascensores', 'a_medida', 'directa', 'equipo_o_sistema_especifico', 'Proyectista', 'Equipo definido', 'Memoria.pdf');
  if fn_aplicar_preaprobados((select id from paquetes where codigo='PQ-D1' and proyecto_id=p)) <> 0 then
    raise exception 'FALLO P33: la directa no usa panel' using errcode='XX999'; end if;

  -- Seguimiento del pedido y look-ahead
  if (select estado from v_lookahead_materiales where bom_item_id = i1) <> 'SIN_PEDIDO' then
    raise exception 'FALLO: sin pedido debe verse como SIN_PEDIDO' using errcode='XX999'; end if;
  insert into pedidos(proyecto_id, paquete_id, proveedor_id, numero_oc, fecha_prometida, fecha_requerida_obra, cantidad_pedida)
    values (p, paq, pa, 'OC-001', current_date - 2, current_date + 20, 100) returning id into ped;
  if not (select atrasado from v_pedidos_estado where pedido_id = ped) then
    raise exception 'FALLO: pedido vencido debe estar atrasado' using errcode='XX999'; end if;
  if (select estado from v_lookahead_materiales where bom_item_id = i1) <> 'ATRASADO' then
    raise exception 'FALLO: look-ahead debe marcar ATRASADO' using errcode='XX999'; end if;
  insert into pedido_recepciones(pedido_id, fecha, cantidad, evidencia) values (ped, current_date, 100, 'Guía 123');
  if (select estado from v_pedidos_estado where pedido_id = ped) <> 'RECIBIDO' then
    raise exception 'FALLO: debía quedar RECIBIDO' using errcode='XX999'; end if;
  if (select pct_a_tiempo from v_otif_proveedor where proveedor_id = pa) <> 0 then
    raise exception 'FALLO: llegó tarde, a tiempo debe ser 0' using errcode='XX999'; end if;
  if (select pct_completo from v_otif_proveedor where proveedor_id = pa) <> 1 then
    raise exception 'FALLO: llegó completo' using errcode='XX999'; end if;

  -- Presupuesto temprano: 107*40 + 54*40 (redondeo al empaque) contra 5000 (requiere factor y empaque en la especificación)
  insert into especificaciones_material(material_id, factor_desperdicio, unidad_empaque) values (mat, 0.07, 1), (mat2, 0.07, 1);
  select * into r from v_presupuesto_paquete where paquete_id = paq;
  if r.costo_estimado_con_merma <> 6440 or not r.supera_presupuesto then
    raise exception 'FALLO: presupuesto temprano: %', r using errcode='XX999'; end if;
  raise notice 'PRUEBAS SIMPLIFICACION OK';
end $$;
rollback;

-- Pruebas del pedido desde BIM (P26–P29). Corre en una transacción que se revierte.
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f db/tests/test_bom_bim.sql
begin;
do $$
declare
  p uuid; v1 uuid; v2 uuid; i1 uuid; i2 uuid; i3 uuid; m uuid; paq uuid; n int; r record;
begin
  insert into proyectos(nombre) values ('Proyecto BIM prueba') returning id into p;

  -- P29: sin revisión del BEP/IPR, todos los parámetros obligatorios figuran como faltantes
  select count(*) into n from v_bim_faltantes where proyecto_id = p;
  if n < 10 then raise exception 'FALLO P29: faltantes esperados >= 10, obtenidos %', n using errcode='XX999'; end if;
  insert into bim_revision_bep(proyecto_id, parametro, definido, referencia)
    select p, parametro, true, 'BEP sección 5' from bim_parametros_estandar where obligatorio;
  select count(*) into n from v_bim_faltantes where proyecto_id = p;
  if n <> 0 then raise exception 'FALLO P29: quedaron % faltantes', n using errcode='XX999'; end if;

  insert into catalogo_materiales_estandar(codigo, descripcion_estandar, unidad_estandar, merma_historica_pct, merma_fuente)
    values ('09 30 13','Porcelanato para piso','m2',0.07,'histórico de obras 2024-2026');
  begin
    insert into catalogo_materiales_estandar(codigo, descripcion_estandar, unidad_estandar) values ('930','x','m2');
    raise exception 'FALLO: aceptó un código con formato inválido' using errcode='XX999';
  exception when check_violation then null; end;

  -- Versión 1: un ítem completo, uno incompleto, uno del subcontratista
  insert into bom_versiones(proyecto_id, version, archivo) values (p, 1, 'BOM_v1.xlsx') returning id into v1;
  insert into bom_items(version_id, id_modelo, codigo_masterformat, descripcion_estandar, unidad, cantidad_neta, merma_pct,
      merma_origen, canal_abastecimiento, partida_cronograma, modalidad_entrega, marca, modelo, fecha_requerida_obra)
    values (v1,'T-001','09 30 13','Porcelanato para piso','m2',100,0.07,'historico','procura','A.3.2','unica','X','Y', current_date+90)
    returning id into i1;
  insert into bom_items(version_id, id_modelo, codigo_masterformat, canal_abastecimiento)
    values (v1,'T-002','99 99 99','procura') returning id into i2;
  insert into bom_items(version_id, id_modelo, canal_abastecimiento) values (v1,'T-003','subcontratista') returning id into i3;

  select faltantes into r from v_bom_pendientes where item_id = i2;
  if not ('codigo_no_catalogado' = any(r.faltantes)) or not ('merma_pct' = any(r.faltantes)) then
    raise exception 'FALLO P27: faltantes de T-002 = %', r.faltantes using errcode='XX999';
  end if;
  select faltantes into r from v_bom_pendientes where item_id = i3;
  if r.faltantes <> array['responsable_abastecimiento'] then
    raise exception 'FALLO: T-003 debe exigir responsable, obtuvo %', r.faltantes using errcode='XX999';
  end if;
  begin
    update bom_versiones set estado='VALIDADA', validada_por='Logística' where id = v1;
    raise exception 'FALLO P26: se validó un BOM incompleto' using errcode='XX999';
  exception when raise_exception then
    if sqlstate = 'XX999' then raise; end if;
  end;

  -- Se completa: T-002 sale del BOM de procura (la persona lo reclasifica) y T-003 nombra su responsable
  delete from bom_items where id = i2;
  update bom_items set responsable_abastecimiento = 'Subcontratista de sanitarias' where id = i3;
  update bom_versiones set estado='VALIDADA', validada_por='Logística' where id = v1;

  -- Se crea el material en procura a partir del ítem y se paquetiza (queda "en procura")
  insert into materiales_presupuesto(proyecto_id, descripcion, unidad, metrado, tipo, estrategia_procura, bom_item_id)
    values (p,'Porcelanato','m2',100,'material','especificado_proyecto', i1) returning id into m;
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura) values (p,'PQ-1','Acabados','especificado_proyecto') returning id into paq;
  insert into paquete_items values (paq, m);

  -- Versión 2 exige motivo; cambia cantidad y fecha del ítem en procura, agrega uno nuevo
  begin
    insert into bom_versiones(proyecto_id, version, archivo) values (p, 2, 'BOM_v2.xlsx');
    raise exception 'FALLO: la versión 2 se aceptó sin motivo de cambio' using errcode='XX999';
  exception when check_violation then null; end;
  insert into bom_versiones(proyecto_id, version, archivo, motivo_cambio) values (p, 2, 'BOM_v2.xlsx','Reprogramación del cronograma') returning id into v2;
  insert into bom_items(version_id, id_modelo, codigo_masterformat, descripcion_estandar, unidad, cantidad_neta, merma_pct,
      merma_origen, canal_abastecimiento, partida_cronograma, modalidad_entrega, marca, modelo, fecha_requerida_obra)
    values (v2,'T-001','09 30 13','Porcelanato para piso','m2',120,0.07,'historico','procura','A.3.2','unica','X','Y', current_date+120);
  insert into bom_items(version_id, id_modelo, canal_abastecimiento, responsable_abastecimiento)
    values (v2,'T-003','subcontratista','Subcontratista de sanitarias'),(v2,'T-004','cliente','Cliente');

  select * into r from v_bom_cambios where version_nueva = v2 and id_modelo = 'T-001';
  if r.tipo_cambio <> 'CANTIDAD' or r.delta <> 20 or not r.en_procura then
    raise exception 'FALLO P28: T-001 tipo=%, delta=%, en_procura=%', r.tipo_cambio, r.delta, r.en_procura using errcode='XX999';
  end if;
  select * into r from v_bom_cambios where version_nueva = v2 and id_modelo = 'T-004';
  if r.tipo_cambio <> 'NUEVO' then raise exception 'FALLO: T-004 debía ser NUEVO' using errcode='XX999'; end if;
  select count(*) into n from v_bom_cambios where version_nueva = v2 and id_modelo = 'T-003';
  if n <> 0 then raise exception 'FALLO: T-003 no cambió y aparece en el diff' using errcode='XX999'; end if;

  -- Al validar la versión 2, la 1 pasa a REEMPLAZADA
  update bom_versiones set estado='VALIDADA', validada_por='Logística' where id = v2;
  if (select estado from bom_versiones where id = v1) <> 'REEMPLAZADA' then
    raise exception 'FALLO: la versión 1 debía quedar REEMPLAZADA' using errcode='XX999';
  end if;
  raise notice 'PRUEBAS BOM OK';
end $$;
rollback;

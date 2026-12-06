-- Pruebas de la selección de proveedores por paquete (P30, P31, P07). Transacción que se revierte.
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f db/tests/test_seleccion_proveedores.sql
begin;
do $$
declare
  p uuid; m uuid; paq uuid; bv uuid; bi uuid; td uuid; pa uuid; pb uuid; pc uuid; r record; n int;
begin
  insert into proyectos(nombre) values ('Proyecto selección prueba') returning id into p;
  insert into bom_versiones(proyecto_id, version, archivo) values (p, 1, 'BOM_v1.xlsx') returning id into bv;
  insert into bom_items(version_id, id_modelo, codigo_masterformat, canal_abastecimiento)
    values (bv, 'T-001', '09 30 13', 'procura') returning id into bi;
  insert into materiales_presupuesto(proyecto_id, descripcion, unidad, metrado, tipo, estrategia_procura, bom_item_id)
    values (p, 'Porcelanato', 'm2', 100, 'material', 'especificado_proyecto', bi) returning id into m;
  insert into especificaciones_material(material_id, marca, modelo) values (m, 'MarcaX', 'ModY');
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura)
    values (p, 'PQ-S', 'Acabados', 'especificado_proyecto') returning id into paq;
  insert into paquete_items values (paq, m);

  insert into proveedores(razon_social, homologado, zonas_cobertura) values ('Distribuidor A', true, array['Lima']) returning id into pa;
  insert into proveedores(razon_social) values ('Proveedor B sin autorización') returning id into pb;
  insert into proveedores(razon_social, revision_seguridad) values ('Proveedor C congelado', true) returning id into pc;
  insert into proveedor_familias values (pa, '09 30'), (pb, '09'), (pc, '09 30 13');
  insert into proveedor_autorizaciones(proveedor_id, marca, tipo, evidencia, vigente_hasta)
    values (pa, 'MarcaX', 'distribuidor_autorizado', 'Carta_MarcaX_DistribuidorA.pdf', current_date + 365);

  -- Panel: A y B coinciden por familia; C (congelado) no aparece
  select count(*) into n from v_panel_candidatos where paquete_id = paq;
  if n <> 2 then raise exception 'FALLO panel: esperados 2 candidatos, obtenidos %', n using errcode='XX999'; end if;

  -- Estado inicial del paquete
  select etapa into r from v_estado_paquetes where paquete_id = paq;
  if r.etapa <> 'DOCUMENTO_Y_PROVEEDORES_PENDIENTES' then
    raise exception 'FALLO etapa inicial: %', r.etapa using errcode='XX999'; end if;

  -- Propuestos por el agente: no necesitan aprobación; aprobar B sin autorización de marca falla (P31)
  insert into paquete_invitados(paquete_id, proveedor_id, origen, motivo) values (paq, pa, 'directorio', 'cubre 09 30'), (paq, pb, 'directorio', 'cubre 09');
  select alertas into r from v_invitado_alertas where paquete_id = paq and proveedor_id = pb;
  if not exists (select 1 from unnest(r.alertas) a where a like 'sin_autorizacion_de_marca%') or not ('no_homologado' = any(r.alertas)) then
    raise exception 'FALLO alertas de B: %', r.alertas using errcode='XX999'; end if;
  begin
    update paquete_invitados set estado='APROBADO', aprobado_por='Logística' where paquete_id = paq and proveedor_id = pb;
    raise exception 'FALLO P31: se aprobó un proveedor sin autorización de marca' using errcode='XX999';
  exception when raise_exception then if sqlstate = 'XX999' then raise; end if; end;
  -- con excepción documentada sí se puede
  update paquete_invitados set estado='APROBADO', aprobado_por='Logística', excepcion_motivo='Stock inmediato; el fabricante confirma garantía por escrito'
    where paquete_id = paq and proveedor_id = pb;
  -- A tiene autorización: se aprueba sin excepción
  update paquete_invitados set estado='APROBADO', aprobado_por='Logística' where paquete_id = paq and proveedor_id = pa;

  -- Una persona debe aprobar o excluir
  begin
    insert into paquete_invitados(paquete_id, proveedor_id, origen, estado) values (paq, pc, 'directorio', 'EXCLUIDO');
    raise exception 'FALLO: se excluyó sin aprobador' using errcode='XX999';
  exception when check_violation then null; end;
  -- P07: un congelado no se aprueba
  begin
    insert into paquete_invitados(paquete_id, proveedor_id, origen, estado, aprobado_por) values (paq, pc, 'indicado_por_persona', 'APROBADO', 'Logística');
    raise exception 'FALLO P07: se aprobó un proveedor congelado' using errcode='XX999';
  exception when raise_exception then if sqlstate = 'XX999' then raise; end if; end;

  -- P30: el RFQ exige documento aprobado e invitado aprobado
  insert into tdr(paquete_id, contenido_md) values (paq, 'Ficha') returning id into td;
  begin
    insert into rfq_envios(tdr_id, proveedor_id, codigo_rfq) values (td, pa, 'RFQ-1');
    raise exception 'FALLO P30: RFQ con documento sin aprobar' using errcode='XX999';
  exception when raise_exception then if sqlstate = 'XX999' then raise; end if; end;
  update tdr set aprobado_por = 'Residente', aprobado_en = now() where id = td;
  select etapa into r from v_estado_paquetes where paquete_id = paq;
  if r.etapa <> 'LISTO_PARA_BORRADORES' then raise exception 'FALLO etapa: %', r.etapa using errcode='XX999'; end if;
  begin
    insert into rfq_envios(tdr_id, proveedor_id, codigo_rfq) values (td, pc, 'RFQ-2');
    raise exception 'FALLO P30: RFQ a un proveedor no invitado' using errcode='XX999';
  exception when raise_exception then if sqlstate = 'XX999' then raise; end if; end;
  insert into rfq_envios(tdr_id, proveedor_id, codigo_rfq) values (td, pa, 'RFQ-1');
  select etapa, rfq_enviados into r from v_estado_paquetes where paquete_id = paq;
  if r.etapa <> 'RFQ_ENVIADO' or r.rfq_enviados <> 1 then raise exception 'FALLO etapa final: %', r.etapa using errcode='XX999'; end if;

  raise notice 'PRUEBAS SELECCION OK';
end $$;
rollback;

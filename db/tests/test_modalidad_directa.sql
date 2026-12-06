-- Pruebas de la modalidad de contratación (P32, P33). Transacción que se revierte.
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f db/tests/test_modalidad_directa.sql
begin;
do $$
declare p uuid; paq uuid; pa uuid; pb uuid; td uuid;
begin
  insert into proyectos(nombre) values ('Proyecto directa prueba') returning id into p;
  insert into proveedores(razon_social, homologado) values ('Proveedor A', false) returning id into pa;
  insert into proveedores(razon_social) values ('Proveedor B') returning id into pb;

  -- P32: una causal técnica (ascensor, marca, sistema codiseñado) exige documento de respaldo
  begin
    insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad,
        decision_directa_origen, decision_directa_por, decision_directa_motivo)
      values (p, 'PQ-D00', 'Muro cortina', 'a_medida', 'directa', 'codisenado_con_proveedor', 'Proyectista', 'Diseñado con el proveedor');
    raise exception 'FALLO P32: causal técnica sin documento' using errcode='XX999';
  exception when check_violation then null; end;
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad,
      decision_directa_origen, decision_directa_por, decision_directa_motivo, decision_directa_doc)
    values (p, 'PQ-D00', 'Escaleras eléctricas', 'especificado_proyecto', 'directa', 'equipo_o_sistema_especifico',
            'Proyectista', 'Equipo del fabricante definido en el diseño', 'Memoria_MEP.pdf');
  -- P32: la directa exige quién decide, desde dónde y por qué
  begin
    insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad)
      values (p, 'PQ-D0', 'Equipo definido', 'a_medida', 'directa');
    raise exception 'FALLO P32: directa sin decisión registrada' using errcode='XX999';
  exception when check_violation then null; end;
  begin
    insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad)
      values (p, 'PQ-S0', 'Subasta mal clasificada', 'a_medida', 'subasta');
    raise exception 'FALLO: subasta con estrategia a_medida' using errcode='XX999';
  exception when check_violation then null; end;

  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad,
      decision_directa_origen, decision_directa_por, decision_directa_motivo, decision_directa_doc)
    values (p, 'PQ-D1', 'Ascensores', 'a_medida', 'directa', 'directorio_o_gerencia', 'Gerente general',
            'Proveedor con garantía global ya negociada por la empresa', 'Acta_gerencia_2026-12.pdf')
    returning id into paq;

  -- P33: el proveedor lo indica la persona; el agente no lo propone
  begin
    insert into paquete_invitados(paquete_id, proveedor_id, origen) values (paq, pa, 'sugerido_agente');
    raise exception 'FALLO P33: el agente propuso un proveedor en una directa' using errcode='XX999';
  exception when raise_exception then if sqlstate = 'XX999' then raise; end if; end;
  insert into paquete_invitados(paquete_id, proveedor_id, origen, motivo, estado, aprobado_por)
    values (paq, pa, 'indicado_por_persona', 'Decisión de gerencia', 'APROBADO', 'Gerente general');
  -- un segundo aprobado no se admite
  begin
    insert into paquete_invitados(paquete_id, proveedor_id, origen, estado, aprobado_por)
      values (paq, pb, 'indicado_por_persona', 'APROBADO', 'Logística');
    raise exception 'FALLO P33: dos aprobados en una directa' using errcode='XX999';
  exception when raise_exception then if sqlstate = 'XX999' then raise; end if; end;

  -- Un paquete de concurso con dos invitados no puede pasar a directa
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura, modalidad)
    values (p, 'PQ-C1', 'Concurso', 'a_medida', 'concurso') returning id into paq;
  insert into paquete_invitados(paquete_id, proveedor_id, origen, estado, aprobado_por)
    values (paq, pa, 'directorio', 'APROBADO', 'Logística'), (paq, pb, 'directorio', 'APROBADO', 'Logística');
  begin
    update paquetes set modalidad = 'directa', decision_directa_origen='directorio_o_gerencia', decision_directa_por='Residente',
      decision_directa_motivo='Cambio de criterio' where id = paq;
    raise exception 'FALLO P33: pasó a directa con dos aprobados' using errcode='XX999';
  exception when raise_exception then if sqlstate = 'XX999' then raise; end if; end;

  -- La directa llega al RFQ por el mismo control (P30)
  select id into paq from paquetes where codigo = 'PQ-D1' and proyecto_id = p;
  insert into tdr(paquete_id, contenido_md, aprobado_por) values (paq, 'TdR', 'Residente') returning id into td;
  insert into rfq_envios(tdr_id, proveedor_id, codigo_rfq) values (td, pa, 'RFQ-D1');
  raise notice 'PRUEBAS MODALIDAD OK';
end $$;
rollback;

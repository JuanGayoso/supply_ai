-- Pruebas de las reglas SQL de estrategias de procura.
-- Todo corre dentro de una transacción que se revierte (ROLLBACK): no deja datos.
-- Ejecutar sobre una base de pruebas con db/schema.sql ya cargado:
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f db/tests/test_estrategias_procura.sql
-- Los valores numéricos son de ejemplo para la prueba, no recomendaciones.
begin;

do $$
declare
  p uuid; m_ok uuid; m_otro uuid; m_sin uuid; paq uuid; prov uuid; ac uuid;
  v numeric; u numeric; d date; h int; n int;
begin
  insert into proyectos(nombre) values ('Proyecto prueba') returning id into p;
  insert into materiales_presupuesto(proyecto_id, descripcion, unidad, metrado, tipo, estrategia_procura)
    values (p, 'Porcelanato marca X modelo Y', 'm2', 100, 'material', 'especificado_proyecto') returning id into m_ok;
  insert into materiales_presupuesto(proyecto_id, descripcion, unidad, metrado, tipo, estrategia_procura)
    values (p, 'Acero corrugado', 'kg', 5000, 'material', 'acuerdo_comercial') returning id into m_otro;
  insert into materiales_presupuesto(proyecto_id, descripcion, unidad, metrado, tipo)
    values (p, 'Material sin clasificar', 'und', 1, 'material') returning id into m_sin;
  insert into paquetes(proyecto_id, codigo, nombre, estrategia_procura)
    values (p, 'PQ-C1', 'Acabados especificados', 'especificado_proyecto') returning id into paq;

  -- P13: un paquete, una estrategia
  insert into paquete_items values (paq, m_ok);   -- misma estrategia: debe pasar
  begin
    insert into paquete_items values (paq, m_otro);
    raise exception 'FALLO P13: se aceptó un material de otra estrategia' using errcode = 'XX999';
  exception when raise_exception then null; end;
  begin
    insert into paquete_items values (paq, m_sin);
    raise exception 'FALLO P13: se aceptó un material sin clasificar' using errcode = 'XX999';
  exception when raise_exception then null; end;

  -- Cantidad con desperdicio y unidad de empaque: 100 * 1.10 = 110 -> ceil(110 / 1.44) = 77 cajas -> 110.88
  insert into especificaciones_material(material_id, unidad_empaque, factor_desperdicio, fecha_requerida_obra)
    values (m_ok, 1.44, 0.10, current_date + 100);
  select cantidad_compra into v from v_cantidad_compra where material_id = m_ok;
  if v is distinct from 110.88 then
    raise exception 'FALLO cantidad: esperado 110.88, obtenido %', v using errcode = 'XX999';
  end if;
  -- con reposición de 10: ceil(120 / 1.44) = 84 cajas -> 120.96
  update especificaciones_material set reposicion_cantidad = 10 where material_id = m_ok;
  select cantidad_compra into v from v_cantidad_compra where material_id = m_ok;
  if v is distinct from 120.96 then
    raise exception 'FALLO cantidad con reposición: esperado 120.96, obtenido %', v using errcode = 'XX999';
  end if;
  -- P16: sin factor de desperdicio validado no hay cantidad
  update especificaciones_material set factor_desperdicio = null where material_id = m_ok;
  select cantidad_compra into v from v_cantidad_compra where material_id = m_ok;
  if v is not null then
    raise exception 'FALLO P16: hay cantidad sin factor de desperdicio (%)', v using errcode = 'XX999';
  end if;
  update especificaciones_material set factor_desperdicio = 0.10 where material_id = m_ok;

  -- Ruta de procura: 10+5+30+35+7+3+10 = 100 días críticos; la etapa en paralelo (20) no suma
  insert into procura_etapas(material_id, orden, etapa, dias) values
    (m_ok, 1, 'aprobacion_muestras', 10), (m_ok, 2, 'decision_oc', 5), (m_ok, 3, 'fabricacion', 30),
    (m_ok, 4, 'transito', 35), (m_ok, 5, 'nacionalizacion', 7), (m_ok, 6, 'transporte_obra', 3),
    (m_ok, 7, 'colchon', 10);
  insert into procura_etapas(material_id, orden, etapa, dias, en_ruta_critica)
    values (m_ok, 8, 'tramite_paralelo', 20, false);
  select dias_procura, fecha_limite_decision, dias_holgura into n, d, h
    from v_procura_critica where material_id = m_ok;
  if n <> 100 or d <> current_date or h <> 0 then
    raise exception 'FALLO procura: dias=%, limite=%, holgura=%', n, d, h using errcode = 'XX999';
  end if;

  -- Crédito disponible: toma el último corte por proveedor y moneda
  insert into proveedores(razon_social) values ('Proveedor Acero SAC') returning id into prov;
  insert into lineas_credito(proveedor_id, monto_aprobado, saldo_utilizado, fecha_corte) values
    (prov, 500000, 100000, current_date - 30), (prov, 500000, 350000, current_date);
  select count(*), max(disponible) into n, v from v_credito_disponible where proveedor_id = prov;
  if n <> 1 or v <> 150000 then
    raise exception 'FALLO crédito: filas=%, disponible=%', n, v using errcode = 'XX999';
  end if;

  -- P18: no se entrega a obra una cartilla sin verificación humana ni fuentes
  begin
    insert into cartillas_material(material_id, entregada_a_obra_en) values (m_ok, now());
    raise exception 'FALLO P18: cartilla sin verificar entregada a obra' using errcode = 'XX999';
  exception when check_violation then null; end;
  insert into cartillas_material(material_id, fuentes, verificada_por, verificada_en, entregada_a_obra_en)
    values (m_ok, '[{"doc":"Manual de instalación","pagina":3}]', 'Residente', now(), now());

  -- P21: subasta sin reglas aprobadas ni precio de referencia no puede salir de PREPARACION
  begin
    insert into subastas_inversas(paquete_id, estado) values (paq, 'APROBADA');
    raise exception 'FALLO P21: subasta aprobada sin reglas' using errcode = 'XX999';
  exception when check_violation then null; end;
  insert into subastas_inversas(paquete_id, estado, precio_referencia_total, reglas_aprobadas_por)
    values (paq, 'APROBADA', 1000, 'Logística');

  -- P25: una subasta no pasa de APROBADA sin conductor ni kit de conducción
  begin
    update subastas_inversas set estado = 'EJECUTADA' where paquete_id = paq;
    raise exception 'FALLO P25: subasta ejecutada sin conductor ni kit' using errcode = 'XX999';
  exception when check_violation then null; end;
  update subastas_inversas set estado = 'EJECUTADA', conducida_por = 'Logística', kit_preparado_en = now()
    where paquete_id = paq;

  -- P08: quien propone no aprueba
  begin
    insert into decision_records(contenido_md, propuesto_por, aprobado_por) values ('x', 'agente', 'agente');
    raise exception 'FALLO P08: la misma persona propuso y aprobó' using errcode = 'XX999';
  exception when check_violation then null; end;

  -- Acuerdos marco: solo B y D; consumo vs. banda
  begin
    insert into acuerdos_marco(proveedor_id, estrategia_procura, familia, vigente_desde, vigente_hasta)
      values (prov, 'a_medida', 'x', current_date, current_date + 1);
    raise exception 'FALLO: acuerdo marco con estrategia a_medida' using errcode = 'XX999';
  exception when check_violation then null; end;
  insert into acuerdos_marco(proveedor_id, estrategia_procura, familia, vigente_desde, vigente_hasta, volumen_minimo, volumen_maximo)
    values (prov, 'acuerdo_comercial', 'acero corrugado', current_date, current_date + 365, 1000, 2000)
    returning id into ac;
  insert into consumos_acuerdo(acuerdo_id, fecha, item, cantidad) values
    (ac, current_date, 'acero', 500), (ac, current_date, 'acero', 250);
  select consumido, uso_del_maximo into v, u from v_consumo_vs_acuerdo where acuerdo_id = ac;
  if v <> 750 or u <> 0.375 then
    raise exception 'FALLO consumo: consumido=%, uso=%', v, u using errcode = 'XX999';
  end if;

  raise notice 'TODAS LAS PRUEBAS OK';
end $$;

rollback;

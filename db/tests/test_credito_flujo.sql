-- Pruebas de la proyección de crédito y las alertas (P22–P23). Corre en una transacción que se revierte.
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f db/tests/test_credito_flujo.sql
-- Los montos son de ejemplo para la prueba.
begin;
do $$
declare
  prov uuid; pa uuid; pb uuid; mes0 date := date_trunc('month', current_date)::date;
  r record; n int;
begin
  insert into proveedores(razon_social) values ('Proveedor credito prueba') returning id into prov;
  insert into proyectos(nombre) values ('Proyecto A') returning id into pa;
  insert into proyectos(nombre) values ('Proyecto B (nuevo)') returning id into pb;

  -- Línea 1,000,000 con 600,000 usados al corte (mes actual)
  insert into lineas_credito(proveedor_id, monto_aprobado, saldo_utilizado, fecha_corte)
    values (prov, 1000000, 600000, current_date);
  -- Proyecto A consume 200k en +1 y +2 meses; libera 300k en +3
  insert into credito_flujo(proveedor_id, proyecto_id, mes, movimiento, monto, estado) values
    (prov, pa, (mes0 + interval '1 month')::date, 'consumo', 200000, 'COMPROMETIDO'),
    (prov, pa, (mes0 + interval '2 month')::date, 'consumo', 200000, 'COMPROMETIDO'),
    (prov, pa, (mes0 + interval '3 month')::date, 'liberacion', 300000, 'PROYECTADO');

  -- Sin proyecto nuevo: 800k (80%), 1,000k (100%), 700k -> RIESGO (>=85%) desde +2, sin exceso
  select * into r from v_alertas_credito where proveedor_id = prov;
  if r.nivel is distinct from 'RIESGO' then
    raise exception 'FALLO: esperado RIESGO, obtenido %', r.nivel using errcode = 'XX999';
  end if;
  if r.primer_mes_riesgo <> (mes0 + interval '2 month')::date then
    raise exception 'FALLO: primer mes de riesgo %', r.primer_mes_riesgo using errcode = 'XX999';
  end if;

  -- Entra el Proyecto B (PROPUESTO): consume 350k en +2 y libera 100k en +4
  insert into credito_flujo(proveedor_id, proyecto_id, mes, movimiento, monto, estado) values
    (prov, pb, (mes0 + interval '2 month')::date, 'consumo', 350000, 'PROPUESTO'),
    (prov, pb, (mes0 + interval '4 month')::date, 'liberacion', 100000, 'PROPUESTO');

  -- Con B: +1 800k, +2 1,350k (exceso 350k), +3 1,050k (exceso 50k), +4 950k, +5 950k
  select * into r from v_alertas_credito where proveedor_id = prov;
  if r.nivel <> 'EXCEDIDA' or r.primer_mes_exceso <> (mes0 + interval '2 month')::date
     or r.exceso_maximo <> 350000 or r.mes_pico <> (mes0 + interval '2 month')::date then
    raise exception 'FALLO exceso: nivel=%, primer=%, max=%, pico=%', r.nivel, r.primer_mes_exceso, r.exceso_maximo, r.mes_pico
      using errcode = 'XX999';
  end if;
  -- recomendado: 1,350,000 / 0.85 = 1,588,235 -> incremento 588,235 -> redondeado a 589,000
  if r.incremento_minimo <> 350000 or r.incremento_recomendado <> 589000 then
    raise exception 'FALLO incremento: min=%, rec=%', r.incremento_minimo, r.incremento_recomendado using errcode = 'XX999';
  end if;
  if r.mes_recuperacion <> (mes0 + interval '4 month')::date then
    raise exception 'FALLO recuperación: %', r.mes_recuperacion using errcode = 'XX999';
  end if;
  if r.proyecto_detonante is distinct from pb then
    raise exception 'FALLO detonante: %', r.proyecto_detonante using errcode = 'XX999';
  end if;
  if not r.excede_solo_por_propuestos then
    raise exception 'FALLO: debe exceder solo por propuestos' using errcode = 'XX999';
  end if;

  -- Anular B quita la alerta de exceso
  update credito_flujo set estado = 'ANULADO' where proyecto_id = pb;
  select nivel into r from v_alertas_credito where proveedor_id = prov;
  if r.nivel is distinct from 'RIESGO' then
    raise exception 'FALLO: tras anular B esperado RIESGO, obtenido %', r.nivel using errcode = 'XX999';
  end if;

  -- Un nuevo corte reinicia la base: usados 100k -> sin alertas
  insert into lineas_credito(proveedor_id, monto_aprobado, saldo_utilizado, fecha_corte)
    values (prov, 1000000, 100000, current_date + 1);
  select count(*) into n from v_alertas_credito where proveedor_id = prov;
  if n <> 0 then raise exception 'FALLO: quedaron alertas tras nuevo corte (%)', n using errcode = 'XX999'; end if;

  raise notice 'PRUEBAS CREDITO OK';
end $$;
rollback;

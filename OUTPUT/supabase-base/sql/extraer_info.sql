-- ============================================================
-- Extraer TODA la información del proyecto (esquema public)
-- Supabase -> SQL Editor
--
-- OJO: el SQL Editor solo muestra el resultado de la ÚLTIMA consulta.
-- Selecciona UN bloque con el mouse y pulsa "Run" (corre solo lo seleccionado).
-- Este archivo solo LEE: no modifica nada.
-- ============================================================


-- ------------------------------------------------------------
-- 1) ESTRUCTURA COMPLETA en un solo resultado (JSON)
--    Tablas, columnas, llaves, índices, RLS, políticas, permisos,
--    funciones, triggers y vistas. Copia la celda del resultado.
-- ------------------------------------------------------------
select jsonb_pretty(jsonb_build_object(

  'tablas', (
    select jsonb_agg(jsonb_build_object(
             'tabla', c.relname,
             'rls_activo', c.relrowsecurity) order by c.relname)
    from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relkind = 'r'),

  'columnas', (
    select jsonb_agg(jsonb_build_object(
             'tabla', table_name,
             'columna', column_name,
             'tipo', data_type,
             'acepta_null', is_nullable,
             'default', column_default) order by table_name, ordinal_position)
    from information_schema.columns
    where table_schema = 'public'),

  'restricciones', (   -- PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK
    select jsonb_agg(jsonb_build_object(
             'tabla', conrelid::regclass::text,
             'nombre', conname,
             'definicion', pg_get_constraintdef(oid)) order by conrelid::regclass::text, conname)
    from pg_constraint
    where connamespace = 'public'::regnamespace),

  'indices', (
    select jsonb_agg(jsonb_build_object(
             'tabla', tablename,
             'indice', indexname,
             'definicion', indexdef) order by tablename, indexname)
    from pg_indexes
    where schemaname = 'public'),

  'politicas', (
    select jsonb_agg(jsonb_build_object(
             'tabla', tablename,
             'politica', policyname,
             'comando', cmd,
             'roles', roles,
             'using', qual,
             'with_check', with_check) order by tablename, policyname)
    from pg_policies
    where schemaname = 'public'),

  'permisos_tabla', (
    select jsonb_agg(jsonb_build_object(
             'tabla', table_name,
             'rol', grantee,
             'permiso', privilege_type) order by table_name, grantee, privilege_type)
    from information_schema.role_table_grants
    where table_schema = 'public' and grantee in ('anon', 'authenticated')),

  'permisos_columna', (
    select jsonb_agg(x order by x->>'tabla', x->>'rol', x->>'permiso')
    from (
      select jsonb_build_object(
               'tabla', table_name,
               'rol', grantee,
               'permiso', privilege_type,
               'columnas', string_agg(column_name, ', ' order by column_name)) as x
      from information_schema.column_privileges
      where table_schema = 'public' and grantee in ('anon', 'authenticated')
      group by table_name, grantee, privilege_type
    ) s),

  'funciones', (
    select jsonb_agg(jsonb_build_object(
             'nombre', p.proname,
             'security_definer', p.prosecdef,
             'definicion', pg_get_functiondef(p.oid)) order by p.proname)
    from pg_proc p
    where p.pronamespace = 'public'::regnamespace and p.prokind in ('f', 'p')),

  'triggers', (
    select jsonb_agg(jsonb_build_object(
             'tabla', event_object_table,
             'trigger', trigger_name,
             'momento', action_timing,
             'evento', event_manipulation,
             'accion', action_statement) order by event_object_table, trigger_name)
    from information_schema.triggers
    where trigger_schema = 'public'),

  'vistas', (
    select jsonb_agg(jsonb_build_object(
             'vista', table_name,
             'definicion', view_definition) order by table_name)
    from information_schema.views
    where table_schema = 'public')

)) as estructura;


-- ------------------------------------------------------------
-- 2) Cantidad EXACTA de filas de cada tabla
-- ------------------------------------------------------------
select table_name as tabla,
       (xpath('/row/n/text()',
              query_to_xml(format('select count(*) as n from public.%I', table_name),
                           false, true, '')))[1]::text::bigint as filas
from information_schema.tables
where table_schema = 'public' and table_type = 'BASE TABLE'
order by 1;


-- ------------------------------------------------------------
-- 3) DATOS de cada tabla (corre una por una)
-- ------------------------------------------------------------
select * from public.productos_practica       order by id;
select * from public.clientes_practca         order by created_at;
select * from public.admins_practica;
select * from public.pedidos                  order by id;
select * from public.detalles_pedidos         order by pedido_id, id;
select * from public.historial_estados_pedido order by cambiado_en;


-- ------------------------------------------------------------
-- 4) Usuarios de Authentication y qué son en tu app
--    (si admins_practica no existe, borra esa línea y su columna)
-- ------------------------------------------------------------
select u.id,
       u.email,
       u.created_at,
       u.last_sign_in_at,
       (c.id is not null) as es_cliente,
       (a.id is not null) as es_admin
from auth.users u
left join public.clientes_practca c on c.id = u.id
left join public.admins_practica  a on a.id = u.id
order by u.created_at;

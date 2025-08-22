CREATE VIEW xc.w_tables AS
 SELECT tables.table_name
   FROM information_schema.tables
  WHERE (((tables.table_schema)::name = 'xc'::name) AND ((tables.table_name)::name ~~* 'c\_%'::text));
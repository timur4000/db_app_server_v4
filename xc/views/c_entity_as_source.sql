CREATE VIEW xc.c_entity_as_source AS
 SELECT a_entity.id_entity,
    a_entity.max_nesting,
    a_entity.f_rank,
    a_entity.f_code,
    a_entity.f_group,
    a_entity.f_section,
    a_entity.f_table,
    a_entity.f_tag,
    a_entity.f_read_only AS f_columns,
    a_entity.f_desc
   FROM xm.a_entity
  WHERE ((a_entity.id_entity > 0) AND (a_entity.f_code !~~* 'entity'::text))
  ORDER BY a_entity.f_group, a_entity.f_rank;
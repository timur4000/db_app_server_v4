CREATE VIEW xc.v_list_of_classifiers AS
 SELECT a_entity.id_entity,
    a_entity.max_nesting,
    a_entity.f_rank,
    a_entity.f_code,
    a_entity.f_group,
    a_entity.f_section,
    a_entity.f_table,
    a_entity.f_tag,
    a_entity.f_read_only,
    a_entity.f_desc,
    a_entity.f_service,
    a_entity.flag_insert,
    a_entity.flag_update,
    a_entity.flag_delete
   FROM xm.a_entity
  WHERE ((a_entity.f_code <> '111_entity_111'::text) AND (a_entity.f_table ~~* 'xc.c\_%'::text))
  ORDER BY a_entity.f_group, a_entity.f_section, a_entity.f_rank, a_entity.f_code;
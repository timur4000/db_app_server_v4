CREATE VIEW xc.v_entity_v1 AS
 SELECT e.id_entity AS "IdEntity",
    e.max_nesting AS "MaxNestingLevel",
    e.f_rank AS "RankEntity",
    e.f_code AS "CodeEntity",
    e.f_group AS "GroupEntity",
    e.f_section AS "SectionEntity",
    e.f_table AS "NameTable",
    e.f_tag AS "TagEntity",
    e.f_read_only AS "ReadOnlyColumns",
    e.f_service AS "ServiceInfo",
    (e.flag_insert)::integer AS "FlagInsert",
    (e.flag_update)::integer AS "FlagUpdate",
    (e.flag_delete)::integer AS "FlagDelete",
    ((e.f_table ~~* 'xc.c\_%'::text))::integer AS "FlagClassifier"
   FROM xm.a_entity e
  ORDER BY e.f_rank, e.f_code;
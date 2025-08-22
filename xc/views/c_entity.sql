CREATE VIEW xc.c_entity AS
 SELECT a_entity.id_entity AS id_object,
        CASE
            WHEN (a_entity.id_entity = 0) THEN NULL::integer
            ELSE 0
        END AS id_parent,
    (0)::bigint AS id_reg,
    a_entity.f_code,
    a_entity.f_rank,
    a_entity.f_tag
   FROM xm.a_entity
  ORDER BY a_entity.f_group, a_entity.f_rank;
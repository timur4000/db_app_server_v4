CREATE VIEW xc.v_type_consumption_s2 AS
 WITH RECURSIVE cte_query AS (
         SELECT f.id_object,
            f.id_parent,
            f.id_reg,
            f.f_code,
            f.f_rank,
            f.f_tag,
            f.path_object,
            f.line_parent,
            1 AS level_object
           FROM xc.v_type_consumption_s1 f
          WHERE (f.id_parent IS NULL)
        UNION
         SELECT e.id_object,
            e.id_parent,
            e.id_reg,
            e.f_code,
            e.f_rank,
            e.f_tag,
            (q.path_object || e.path_object) AS path_object,
            (q.line_parent || e.line_parent) AS line_parent,
            (q.level_object + 1) AS level_object
           FROM (xc.v_type_consumption_s1 e
             JOIN cte_query q ON ((e.id_parent = q.id_object)))
        )
 SELECT cte_query.id_object,
    cte_query.id_parent,
    cte_query.id_reg,
    cte_query.f_code,
    cte_query.f_rank,
    cte_query.f_tag,
    cte_query.path_object,
    (';'::text || cte_query.line_parent) AS line_parent,
    cte_query.level_object
   FROM cte_query;
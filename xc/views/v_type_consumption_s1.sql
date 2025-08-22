CREATE VIEW xc.v_type_consumption_s1 AS
 SELECT s.id_object,
        CASE
            WHEN ((s.id_object = 0) OR (s.id_parent = 0)) THEN NULL::integer
            ELSE s.id_parent
        END AS id_parent,
    s.id_reg,
    s.f_code,
    s.f_rank,
    s.f_tag,
    (((s.f_rank || '='::text) || (s.id_object)::text) || '-'::text) AS path_object,
    ((s.id_object)::text || ';'::text) AS line_parent
   FROM xc.c_type_consumption s
  ORDER BY
        CASE
            WHEN ((s.id_object = 0) OR (s.id_parent = 0)) THEN NULL::integer
            ELSE s.id_parent
        END, s.id_object;
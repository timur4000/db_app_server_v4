CREATE VIEW xc.c_status AS
 SELECT a_status.id_object,
    ((sign((NULLIF(a_status.id_object, 0))::double precision) - (1)::double precision))::integer AS id_parent,
    (0)::bigint AS id_reg,
    a_status.f_code,
    a_status.f_rank,
    a_status.f_tag
   FROM xm.a_status
  ORDER BY a_status.f_rank;
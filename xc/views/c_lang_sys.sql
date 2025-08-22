CREATE VIEW xc.c_lang_sys AS
 SELECT a_lang.id_object,
    ((sign((NULLIF(a_lang.id_object, 0))::double precision) - (1)::double precision))::integer AS id_parent,
    (0)::bigint AS id_reg,
    a_lang.f_code,
    a_lang.f_rank,
    a_lang.f_tag
   FROM xm.a_lang
  ORDER BY a_lang.f_rank;
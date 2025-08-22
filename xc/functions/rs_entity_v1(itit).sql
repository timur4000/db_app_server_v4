CREATE FUNCTION xc.rs_entity_v1(v_id_lang integer, v_code_lang text DEFAULT ''::text, v_id_entity integer DEFAULT 0, v_code_entity text DEFAULT ''::text) RETURNS TABLE(id_object integer, id_parent integer, level_object integer, id_reg bigint, f_code text, f_rank text, f_tag text, f_name text, f_short text, f_note text, path_object text, line_parent text)
    LANGUAGE plpgsql
    AS $$

BEGIN

v_id_lang   := xm.f_get_id_lang(v_id_lang, v_code_lang);
v_id_entity := xm.f_get_id_entity(v_id_entity, v_code_entity);


RETURN QUERY

SELECT  

t1.id_object,
t1.id_parent,
1::INT4 AS level_object,
t1.id_reg,
t1.f_code,
t1.f_rank,
t1.f_tag,
 
COALESCE(t2.f_name,  ''::TEXT) AS f_name, 
COALESCE(t2.f_desc,  ''::TEXT) AS f_short,
COALESCE(t2.f_note,  ''::TEXT) AS f_note,  

'0'::TEXT AS path_object,
'0'::TEXT AS line_parent

FROM

  xc.c_entity t1

LEFT JOIN 

  ( SELECT * FROM xm.a_entity_txt WHERE id_lang = v_id_lang )  t2

  ON t1.id_object = t2.id_entity

WHERE t1.id_object = v_id_entity OR v_id_entity < 1

ORDER BY t1.f_rank, t1.f_code;

END; $$;
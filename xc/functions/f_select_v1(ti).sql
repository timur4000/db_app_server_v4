CREATE FUNCTION xc.f_select_v1(v_code_entity text, v_id_object integer) RETURNS TABLE(id_object integer, id_parent integer, id_reg bigint, f_code text, f_rank text, f_tag text, path_object text, line_parent text)
    LANGUAGE plpgsql
    AS $_$

DECLARE
 
  v_view TEXT := 'xc.v_' || v_code_entity || '_s1';

BEGIN ---- Выборка данных из классификаторов ----

v_id_object := COALESCE(v_id_object, 0);

RETURN QUERY EXECUTE  
'SELECT id_object,id_parent,id_reg,f_code,f_rank,f_tag,path_object,line_parent FROM ' || v_view || ' WHERE id_object = $1'
USING v_id_object;

END;

$_$;
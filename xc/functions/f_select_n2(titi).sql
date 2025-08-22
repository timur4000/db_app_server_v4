CREATE FUNCTION xc.f_select_n2(v_code_entity text, v_id_lang integer, v_code_lang text DEFAULT ''::text, v_id_object integer DEFAULT 0) RETURNS TABLE(id_object integer, id_parent integer, id_reg bigint, f_code text, f_rank text, f_tag text, path_object text, line_parent text, f_name text, f_short text, f_note text)
    LANGUAGE plpgsql
    AS $$

DECLARE
 
  v_view TEXT := 'xc.v_' || v_code_entity || '_s2';  v_id_entity INTEGER; x_where TEXT = ''::TEXT; 

BEGIN ---- Выборка данных из классификаторов ----


v_id_lang   := xm.f_get_id_lang   (v_id_lang, v_code_lang);
v_id_entity := xm.f_get_id_entity (v_code_entity,    true);
v_id_object := COALESCE(v_id_object, 0);

IF v_id_object > 0 THEN
   x_where := ' WHERE a1.id_object = ' || v_id_object::TEXT;
END IF;

RETURN QUERY EXECUTE  

'SELECT a1.id_object,a1.id_parent,a1.id_reg,a1.f_code,a1.f_rank,a1.f_tag,a1.path_object,a1.line_parent, COALESCE(a2.f_name, ''''::TEXT) as f_name, COALESCE(a2.f_short, ''''::TEXT) as f_short, COALESCE(a2.f_note, ''''::TEXT) as f_note FROM ' || v_view || ' a1  
 LEFT JOIN (select * from xc.t_classifier where id_entity = ' || v_id_entity::TEXT || ' AND id_lang = ' || v_id_lang::TEXT || ') a2 
 ON a1.id_object = a2.id_object ' || x_where || ' ORDER BY a1.path_object,a1.line_parent,a1.id_object';

END;

$$;
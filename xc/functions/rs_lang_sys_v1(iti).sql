CREATE FUNCTION xc.rs_lang_sys_v1(v_id_lang integer, v_code_lang text DEFAULT ''::text, v_id_object integer DEFAULT 0) RETURNS TABLE(id_object integer, id_parent integer, level_object integer, id_reg bigint, f_code text, f_rank text, f_tag text, f_name text, f_short text, f_note text, path_object text, line_parent text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  v_id_entity   INT4 := 0;
  v_code_entity TEXT := cx.ce_lang_sys();

BEGIN

v_id_lang   := xm.f_get_id_lang   (v_id_lang,   v_code_lang  );
v_id_entity := xm.f_get_id_entity (v_id_entity, v_code_entity);

RETURN QUERY

    SELECT
    
      a.id_object    , 
      a.id_parent    , 
      a.level_object ,
      a.id_reg       , 
      
      a.f_code , 
      a.f_rank , 
      a.f_tag  , 
      
      COALESCE(b.f_name,  v_code_entity || ' ' || a.id_object::TEXT || ' (' || a.f_code || ')') AS f_name, 
      COALESCE(b.f_short, ''::TEXT) AS f_short, 
      COALESCE(b.f_note,  ''::TEXT) AS f_note,  
      
      a.path_object, 
      a.line_parent 
      
      FROM
      
      xc.v_lang_sys_s2 a
      
      LEFT JOIN 
      
      ( SELECT * FROM /* xc.t_classifier */ xm.a_lang_txt WHERE /* id_entity = v_id_entity AND */ id_lang = v_id_lang )  b
      
      ON a.id_object = b.id_object
      
      WHERE a.id_object = v_id_object OR v_id_object < 1
      
      ORDER BY a.path_object, a.id_object;

END; $$;
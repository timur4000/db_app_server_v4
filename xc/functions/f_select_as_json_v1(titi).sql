CREATE FUNCTION xc.f_select_as_json_v1(v_code_entity text, v_id_lang integer, v_code_lang text DEFAULT ''::text, v_id_object integer DEFAULT 0) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE
 
    v_sql_command TEXT; v_result TEXT; x_func_name TEXT;

BEGIN


    v_code_entity := lower(fx.not_null(v_code_entity));

    IF v_code_entity = ''::TEXT THEN
      v_code_entity := 'Argument [v_code_entity] is NULL or EMPTY !!!';
      RAISE  EXCEPTION  '%', v_code_entity;
    END IF;    
    
  
    if (v_code_entity ilike 'xc.c\_%') THEN ---- Если указано имя таблицы то мы сократим его до имени сущности (без схемы и префикса) ----
      v_code_entity := RIGHT(v_code_entity, LENGTH(v_code_entity) - 5);
    END IF;
      
    if not exists(select * from xc.v_list_of_classifiers where f_code ilike v_code_entity) then
      v_code_entity := 'Classifier is not found. Entity code = ' || v_code_entity;
      RAISE  EXCEPTION  '%', v_code_entity;
      ----RETURN '[]'; 
    END IF;
       
    x_func_name := 'rs_' || v_code_entity || '_v1';
  
    IF x_func_name IS NULL THEN
      v_code_entity := 'Variable [x_func_name] is NULL  !!!';
      RAISE  EXCEPTION  '%', v_code_entity;
    END IF;

    IF NOT EXISTS ( SELECT routine_name  FROM information_schema.routines WHERE specific_schema='xc' AND routine_name = x_func_name ) THEN
      v_code_entity := 'Function does not exist: ' || x_func_name;
      RAISE  EXCEPTION  '%', v_code_entity;
    END IF;

    v_id_lang     := xm.f_get_id_lang(v_id_lang, v_code_lang);

    v_id_object   := COALESCE(v_id_object, 0);

    v_sql_command := format('SELECT json_agg(x) FROM ( SELECT id_object as "IdObject",id_parent as "IdParent",level_object as "LevelObject",id_reg as "IdReg",f_code as "CodeObject",f_rank as "RankObject",f_tag as "TagObject",f_name as "NameObject",f_short as "NameShort",f_note as "NoteObject",path_object as "PathObject",line_parent as "LineParent" FROM "xc".%I(%s, (%L)::TEXT, %s) ) x', x_func_name, v_id_lang, v_code_lang, v_id_object);
    
    EXECUTE v_sql_command INTO v_result;
    
    RETURN COALESCE(v_result, '[]');

END;

$$;
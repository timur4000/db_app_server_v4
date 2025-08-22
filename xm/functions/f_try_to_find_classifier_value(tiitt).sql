CREATE FUNCTION xm.f_try_to_find_classifier_value(v_code_entity text, v_id_lang integer, v_id_object integer, v_code_object text DEFAULT ''::text, v_name_object text DEFAULT ''::text) RETURNS integer
    LANGUAGE plpgsql
    AS $$

DECLARE 

  result INTEGER := 0;  x_empty TEXT := ''::TEXT;

BEGIN   ---- Поиск ID объекта по идентификатору, коду, названию ----


  SELECT id_object INTO result FROM xc.f_select_n1(v_code_entity, v_id_lang, x_empty, v_id_object);
  
  IF (result > 0) THEN RETURN result; END IF;
  

  v_code_object := TRIM( COALESCE(v_code_object, x_empty) );

  IF ( LENGTH(v_code_object) > 0 ) THEN   ---- Пытаемся найти значение по коду объекта ----

    SELECT id_object INTO result FROM xc.f_select_n1(v_code_entity, v_id_lang) WHERE f_code = v_code_object ORDER BY f_code LIMIT 1;         
  
    IF (result > 0) THEN RETURN result; END IF;
  
  
    SELECT id_object INTO result FROM xc.f_select_n1(v_code_entity, v_id_lang) WHERE f_code  ILIKE (v_code_object || '%') ORDER BY f_code LIMIT 1;    
  
    IF (result > 0) THEN RETURN result; END IF;
  
   
    SELECT id_object INTO result FROM xc.f_select_n1(v_code_entity, v_id_lang) WHERE f_code  ILIKE ('%' || v_code_object || '%') ORDER BY f_code LIMIT 1;     
  
    IF (result > 0) THEN RETURN result; END IF;
 
  END IF;


  v_name_object := COALESCE(v_name_object, x_empty);


  IF ( LENGTH(v_name_object) > 0  AND TRIM(v_name_object) != x_empty ) THEN   ---- Пытаемся найти значение по названию объекта ----


    v_name_object := LOWER(v_name_object);


    SELECT id_object INTO result FROM xc.f_select_n1(v_code_entity, v_id_lang) WHERE f_name = v_name_object  ORDER BY f_code LIMIT 1;        
  
    IF (result > 0) THEN RETURN result; END IF;
  
  
  
    SELECT id_object INTO result FROM xc.f_select_n1(v_code_entity, v_id_lang) WHERE f_name  ILIKE v_name_object || '%'  ORDER BY f_code LIMIT 1;    
  
    IF (result > 0) THEN RETURN result; END IF;
  
  
  
    SELECT id_object INTO result FROM xc.f_select_n1(v_code_entity, v_id_lang) WHERE f_name ILIKE ('%' || v_name_object || '%') ORDER BY f_code LIMIT 1;     
  
    IF (result > 0) THEN RETURN result; END IF;

  
  END IF;




  RETURN COALESCE(result, 0);

END;
$$;
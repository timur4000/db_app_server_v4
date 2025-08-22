CREATE FUNCTION xc.f_child_max_level(v_code_entity text, v_id_object integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$

DECLARE ---- Находим наибольшую глубину вложенности всех потомков относительно данного объекта ----

  x_level INTEGER := 0;
  result  INTEGER := 0;
  x_line  TEXT;

BEGIN

  SELECT level_object into x_level FROM xc.f_select_v2(v_code_entity) WHERE id_object = v_id_object;
  
  x_line := '%;' || v_id_object::TEXT || ';%';
  
  SELECT MAX(level_object) INTO result
      FROM xc.f_select_v2(v_code_entity)
          WHERE id_object != v_id_object AND line_parent LIKE x_line;
    
    -------- AND path_object LIKE '%=' || v_id_object :: TEXT || '-%';

  result := COALESCE(result, 0);

  result := result - x_level;

  IF (result < 0) THEN
    result := 0;
  END IF;

  result := COALESCE(result, 0);

  RETURN result;

END;

$$;
CREATE FUNCTION xc.f_cycle_path_v1(v_code_entity text) RETURNS TABLE(cycle_path text)
    LANGUAGE plpgsql
    AS $$

BEGIN ---- Выборка данных из классификаторов ----

IF NOT EXISTS ( SELECT * FROM xm.a_entity WHERE f_code = v_code_entity ) THEN

  RETURN QUERY SELECT ''::TEXT as cycle_path FROM xm.a_entity WHERE f_code = v_code_entity;

ELSE

  RETURN QUERY   
  
      WITH RECURSIVE cycle_check AS 
      (
          
          SELECT -- Начальная часть: берем все записи
              id_object,
              id_parent,
              ARRAY[id_object] as path,
              FALSE as has_cycle
          FROM xc.f_select_v1(v_code_entity) 
          
          UNION ALL
            
          SELECT -- Рекурсивная часть
              t.id_object,
              t.id_parent,
              c.path || t.id_object,
              t.id_object = ANY(c.path) as has_cycle
          FROM xc.f_select_v1(v_code_entity)   t
          INNER JOIN cycle_check c ON t.id_parent = c.id_object
          WHERE NOT c.has_cycle
      )
      SELECT DISTINCT  array_to_string(path || id_parent, '-->') as cycle_path
      FROM  cycle_check
      WHERE has_cycle;

END IF;

END;
$$;
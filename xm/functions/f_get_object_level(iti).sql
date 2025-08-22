CREATE FUNCTION xm.f_get_object_level(v_id_entity integer, v_code_entity text, v_id_object integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_result INTEGER := 0;
  x_entity TEXT    := '';
BEGIN ---- Находим уровень вложенности СУЩЕСТВУЮЩЕГО объекта указанного типа ----

      v_id_entity := xm.f_get_id_entity  (v_id_entity, v_code_entity);
      x_entity    := xm.f_get_code_entity(v_id_entity, v_code_entity);
      
      IF v_id_entity > 0 THEN
       
         SELECT level_object INTO v_result FROM xc.f_select_v2(x_entity, v_id_object);

      END IF;
      
      RETURN COALESCE(v_result, 0);

END;
$$;
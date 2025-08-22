CREATE FUNCTION xm.f_max_existing_level(v_id_entity integer, v_code_entity text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_result INTEGER := 0;
  x_entity TEXT    := '';
BEGIN ---- Находим максимальный уровень вложенности среди всех объектов ----

      v_id_entity := xm.f_get_id_entity   (v_id_entity, v_code_entity);
      x_entity    := xm.f_get_code_entity (v_id_entity, v_code_entity);
      
      IF v_id_entity > 0 THEN       
         SELECT MAX(level_object) INTO v_result FROM xc.f_select_v2(x_entity);
      END IF;
      
      RETURN COALESCE(v_result, 0);

END;
$$;
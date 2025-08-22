CREATE FUNCTION xm.f_get_entity_max_level(v_id_entity integer, v_code_entity text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_result INTEGER := 0;
BEGIN ---- Находим наибольший разрешённый уровень вложенности объекта указанного типа ----

      v_id_entity := xm.f_get_id_entity(v_id_entity, v_code_entity);
      
      IF v_id_entity > 0 THEN
         SELECT max_nesting INTO v_result FROM xm.a_entity  WHERE id_entity = v_id_entity;
      END IF;
      
      RETURN COALESCE(v_result, 0);

END;
$$;
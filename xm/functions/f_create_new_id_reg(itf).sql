CREATE FUNCTION xm.f_create_new_id_reg(v_id_entity integer, v_code_entity text DEFAULT ''::text, throw_exception_if_entity_was_not_found boolean DEFAULT false) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_result BIGINT := 0;
BEGIN ---- Регистрация нового объекта в таблице уникальных ID всех объектов ----

      v_id_entity := xm.f_get_id_entity(v_id_entity, v_code_entity);
      
      IF v_id_entity > 0 THEN
         INSERT INTO xm.a_reg (id_entity) VALUES (v_id_entity) RETURNING id_reg INTO v_result;
      END IF;
      
      v_result := COALESCE(v_result, 0);

      IF v_result < 1 AND throw_exception_if_entity_was_not_found THEN
        RAISE EXCEPTION  '%', 'Incorrect entity code or identifier is specified!';
      END IF;

      RETURN  v_result;

END;
$$;
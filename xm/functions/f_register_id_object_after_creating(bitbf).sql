CREATE FUNCTION xm.f_register_id_object_after_creating(v_id_reg bigint, v_id_entity integer, v_code_entity text, v_id_object bigint, throw_exception_if_not_found boolean DEFAULT false) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  x_rows BIGINT; x_hint TEXT;
BEGIN ---- Регистрация нового ID объекта в таблице уникальных ID всех объектов ----
     
      v_id_entity   := xm.f_get_id_entity   (v_id_entity, v_code_entity);
      v_code_entity := xm.f_get_code_entity (v_id_entity, v_code_entity);

      IF EXISTS ( SELECT * from xm.a_reg WHERE id_entity = v_id_entity AND id_object = v_id_object ) THEN
        x_hint := 'Failed to register a new object identifier! An entry with identifier equal to the value of the new object identifier was found in the object registration table; (Object ID = ' || fx.text_or_null(v_id_object) || '; Type = ' || v_code_entity || '; Registration ID = ' || fx.text_or_null(v_id_reg) || ')';
        RAISE EXCEPTION 'The object registration subsystem reports an error!' USING HINT = x_hint;
      END IF;
      
      UPDATE xm.a_reg SET id_object = v_id_object WHERE  id_reg = v_id_reg AND id_entity = v_id_entity AND id_object < 1;
      GET DIAGNOSTICS x_rows = ROW_COUNT;

      IF (x_rows != 1) AND throw_exception_if_not_found THEN
        x_hint := 'Failed to register a new object with ID = ' || fx.text_or_null(v_id_object) || '; (Type = ' || v_code_entity || '; Registration ID = ' || fx.text_or_null(v_id_reg) || ')';
        RAISE EXCEPTION  '%', 'The object registration subsystem reports an error!' USING HINT = x_hint;
      END IF;

      RETURN (x_rows = 1);

END;
$$;
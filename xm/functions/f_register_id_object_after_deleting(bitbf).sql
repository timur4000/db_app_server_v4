CREATE FUNCTION xm.f_register_id_object_after_deleting(v_id_reg bigint, v_id_entity integer, v_code_entity text, v_id_object bigint, throw_exception_if_not_found boolean DEFAULT false) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  x_rows BIGINT; x_hint TEXT;
BEGIN ---- Удаление объекта ----
     
      v_id_entity   := xm.f_get_id_entity   (v_id_entity, v_code_entity);
      v_code_entity := xm.f_get_code_entity (v_id_entity, v_code_entity);

      DELETE FROM xm.a_reg WHERE  id_reg = v_id_reg AND id_entity = v_id_entity AND id_object = v_id_object;
      GET DIAGNOSTICS x_rows = ROW_COUNT;

      IF x_rows = 0 AND throw_exception_if_not_found THEN
        x_hint := 'Failed to delete an object with ID = ' || fx.text_or_null(v_id_object) || '; (Type = ' || v_code_entity || '; Registration ID = ' || fx.text_or_null(v_id_reg) || ')';
        RAISE EXCEPTION 'The object registration subsystem reports an error!' USING HINT = x_hint;
      END IF;

      RETURN (x_rows = 1);

END;
$$;
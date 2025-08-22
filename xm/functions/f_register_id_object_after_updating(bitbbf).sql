CREATE FUNCTION xm.f_register_id_object_after_updating(v_id_reg bigint, v_id_entity integer, v_code_entity text, v_id_object_old bigint, v_id_object_new bigint, throw_exception_if_not_found boolean DEFAULT false) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  x_rows BIGINT; x_hint TEXT;
BEGIN ---- Регистрация изменённого ID объекта в таблице уникальных ID всех объектов ----
     
      v_id_entity   := xm.f_get_id_entity   (v_id_entity, v_code_entity);
      v_code_entity := xm.f_get_code_entity (v_id_entity, v_code_entity);

      IF EXISTS ( SELECT * from xm.a_reg WHERE id_entity = v_id_entity AND id_object = v_id_object_new ) THEN
        x_hint := 'Failed to change the object identifier! An entry with identifier equal to the value of the new object identifier was found in the object registration table; (Current object ID = ' || fx.text_or_null(v_id_object_old) || '; New object ID = ' || fx.text_or_null(v_id_object_new) || '; Type = ' || v_code_entity || '; Registration ID = ' || fx.text_or_null(v_id_reg) || ')';
        RAISE EXCEPTION 'The object registration subsystem reports an error!' USING HINT = x_hint;
      END IF;
      
      UPDATE xm.a_reg SET id_object = v_id_object_new WHERE id_reg = v_id_reg AND id_entity = v_id_entity AND id_object > 0 AND id_object = v_id_object_old AND v_id_object_new > 0;
      GET DIAGNOSTICS x_rows = ROW_COUNT;

      IF ( x_rows != 1 ) AND throw_exception_if_not_found THEN
        x_hint := 'Failed to change the object identifier! (Current object ID = ' || fx.text_or_null(v_id_object_old) || '; New object ID = ' || fx.text_or_null(v_id_object_new) || '; Type = ' || v_code_entity || '; Registration ID = ' || fx.text_or_null(v_id_reg) || ')';
        RAISE EXCEPTION  '%', 'The object registration subsystem reports an error!' USING HINT = x_hint;
      END IF;

      RETURN (x_rows = 1);

END;
$$;
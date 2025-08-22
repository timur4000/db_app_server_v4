CREATE FUNCTION xm.f_get_id_reg(v_id_entity integer, v_code_entity text, v_id_object bigint) RETURNS bigint
    LANGUAGE plpgsql
    AS $$

DECLARE x_result bigint := 0;

BEGIN 

  v_id_entity := xm.f_get_id_entity(v_id_entity, v_code_entity, false);

  SELECT id_reg INTO x_result FROM xm.a_reg WHERE id_entity = v_id_entity AND id_object = v_id_object;
   
  RETURN COALESCE(x_result, 0);

END;
$$;
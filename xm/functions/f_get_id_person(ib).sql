CREATE FUNCTION xm.f_get_id_person(v_id_person integer, v_id_reg bigint) RETURNS integer
    LANGUAGE plpgsql
    AS $$

DECLARE x_result integer := 0;

BEGIN ---- Найти идентификатор персоны если задан идентификатор персоны и идентификатор регистрационной записи ----

  IF (v_id_reg > 0) THEN
     SELECT id_person INTO x_result FROM xm.h_person WHERE id_reg = v_id_reg;
  ELSE
     SELECT id_person INTO x_result FROM xm.h_person WHERE id_person = v_id_person;
  END IF;

  -------- SELECT id_person INTO x_result FROM xm.h_person  WHERE ( id_reg = v_id_reg AND v_id_reg > 0 ) OR ( v_id_reg < 1 AND id_person = v_id_person );
    
  RETURN COALESCE(x_result, 0);

END;
$$;
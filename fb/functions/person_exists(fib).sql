CREATE FUNCTION fb.person_exists(allow_zero_id boolean, v_id_person integer, v_id_reg bigint DEFAULT 0) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

DECLARE x_result integer := 0;

BEGIN
  
  IF (v_id_reg > 0) THEN
     SELECT id_person INTO x_result FROM xm.h_person WHERE id_reg = v_id_reg;
  ELSE
     SELECT id_person INTO x_result FROM xm.h_person WHERE id_person = v_id_person;
  END IF;

  IF v_id_person = 0 AND allow_zero_id THEN
    RETURN TRUE;
  END IF;
    
  RETURN ( COALESCE(x_result, 0) > 0 ); 

END;
$$;
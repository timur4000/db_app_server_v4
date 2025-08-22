CREATE FUNCTION fb.classifier_item_exists(allow_zero_id boolean, v_entity text, v_id_object integer, v_id_reg bigint DEFAULT 0) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

DECLARE x_result integer := 0;

BEGIN

  IF (v_id_reg > 0) THEN
     SELECT id_object INTO x_result FROM xc.f_select_v1(v_entity) WHERE id_reg = v_id_reg;
  ELSE
     SELECT id_object INTO x_result FROM xc.f_select_v1(v_entity, v_id_object); 
  END IF;
  
  IF x_result = 0 AND allow_zero_id THEN
    RETURN TRUE;
  END IF;
    
  RETURN ( COALESCE(x_result, 0) > 0 ); 

END;
$$;
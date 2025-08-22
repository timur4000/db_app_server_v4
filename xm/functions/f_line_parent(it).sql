CREATE FUNCTION xm.f_line_parent(v_id_object integer, v_line_parent text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE

  v_string TEXT    := '';
  v_result BOOLEAN := FALSE;

BEGIN ---- Является ли v_id_object одним из ПРЕДКОВ-ОСНОВАТЕЛЕЙ указанной линии наследования ----

  IF v_id_object = 0 THEN RETURN TRUE; END IF;
  
  v_string := '%;' || v_id_object::TEXT || ';%';
  v_result := v_line_parent LIKE v_string; 
  RETURN v_result;

END;
$$;
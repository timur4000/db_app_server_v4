CREATE FUNCTION xm.f_get_id_person(v_id_person integer, v_access_key text) RETURNS integer
    LANGUAGE plpgsql
    AS $$

DECLARE x_id_user INT4 := fn.non_negative( v_id_person );

BEGIN

  IF   x_id_user > 0 THEN RETURN(x_id_user); END IF;


  v_access_key := fx.not_null(v_access_key);  

  IF (x_id_user < 1) AND v_access_key = xn.text_sys_developer_access_key_for_testing() AND LENGTH(v_access_key) >= 16 THEN
    RETURN xm.f_get_builtin_admin_id_person();
  END IF;
  
  SELECT  id_person     INTO x_id_user FROM xm.sc_access  WHERE k_access = v_access_key;

  RETURN COALESCE(x_id_user, 0);

END;
$$;
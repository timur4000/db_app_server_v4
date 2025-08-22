CREATE FUNCTION fb.is_service_account(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN ---- Данная учётная запись это есть служебная учётная запись ----   
  RETURN EXISTS  ( select * from xm.h_person WHERE id_person = v_id_person and flag_sa = true );
END;
$$;
CREATE FUNCTION ro.is_w_manager(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  RETURN FALSE /*( ro.account ( v_id_person, ro.id_w_manager() ) )*/; END; $$;
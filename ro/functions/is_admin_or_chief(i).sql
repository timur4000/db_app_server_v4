CREATE FUNCTION ro.is_admin_or_chief(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ DECLARE v_result INTEGER;
BEGIN
 RETURN ( ro.account(v_id_person, ro.id_s_admin()) OR ro.account(v_id_person, ro.id_s_main_chief()) );
END;
$$;
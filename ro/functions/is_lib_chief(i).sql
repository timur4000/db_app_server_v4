CREATE FUNCTION ro.is_lib_chief(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  RETURN ( ro.account(v_id_person, ro.id_lib_chief()) ); END; $$;
CREATE FUNCTION ro.is_hr_manager(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  RETURN ( ro.account ( v_id_person, ro.id_hr_manager() ) ); END; $$;
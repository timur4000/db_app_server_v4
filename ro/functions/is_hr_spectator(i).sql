CREATE FUNCTION ro.is_hr_spectator(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  RETURN ( ro.account ( v_id_person, ro.id_hr_spectator() ) ); END; $$;
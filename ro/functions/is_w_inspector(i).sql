CREATE FUNCTION ro.is_w_inspector(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  RETURN ( ro.account ( v_id_person, ro.id_w_inspector() ) ); END; $$;
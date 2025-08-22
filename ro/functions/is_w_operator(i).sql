CREATE FUNCTION ro.is_w_operator(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  RETURN ( ro.account ( v_id_person, ro.id_w_operator() ) ); END; $$;
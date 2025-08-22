CREATE FUNCTION ro.code_cp_watcher() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('cp_watcher'::TEXT); END; $$;
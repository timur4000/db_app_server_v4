CREATE FUNCTION ro.code_cp_inspector() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('cp_inspector'::TEXT); END; $$;
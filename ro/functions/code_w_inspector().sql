CREATE FUNCTION ro.code_w_inspector() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('w_inspector'::TEXT); END; $$;
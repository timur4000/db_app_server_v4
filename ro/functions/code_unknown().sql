CREATE FUNCTION ro.code_unknown() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('unknown'::TEXT); END; $$;
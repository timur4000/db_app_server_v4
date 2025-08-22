CREATE FUNCTION ro.code_lib_bibliographer() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('lib_bibliographer'::TEXT); END; $$;
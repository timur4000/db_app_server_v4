CREATE FUNCTION ro.code_cp_operator() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('cp_operator'::TEXT); END; $$;
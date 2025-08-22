CREATE FUNCTION ro.code_w_operator() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('w_operator'::TEXT); END; $$;
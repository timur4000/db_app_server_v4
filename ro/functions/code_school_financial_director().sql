CREATE FUNCTION ro.code_school_financial_director() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('school_financial_director'::TEXT); END; $$;
CREATE FUNCTION cx.ro_unknown() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('unknown'::TEXT); END; $$;
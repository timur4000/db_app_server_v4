CREATE FUNCTION cx.separator3() RETURNS character
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ( '^' ); END; $$;
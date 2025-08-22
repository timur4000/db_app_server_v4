CREATE FUNCTION cx.separator1() RETURNS character
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ( ':' ); END; $$;
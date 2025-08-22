CREATE FUNCTION cx.separator2() RETURNS character
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ( '|' ); END; $$;
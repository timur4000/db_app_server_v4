CREATE FUNCTION cx.ce_position() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'position'; END; $$;
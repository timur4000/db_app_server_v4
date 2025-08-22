CREATE FUNCTION cx.entity_registrar() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'registrar'; END; $$;
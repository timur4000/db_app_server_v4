CREATE FUNCTION cx.ce_type_registrar() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'type_registrar'; END; $$;
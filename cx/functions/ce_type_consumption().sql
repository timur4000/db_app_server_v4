CREATE FUNCTION cx.ce_type_consumption() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'type_consumption'; END; $$;
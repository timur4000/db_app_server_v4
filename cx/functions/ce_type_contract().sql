CREATE FUNCTION cx.ce_type_contract() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'type_contract'; END; $$;
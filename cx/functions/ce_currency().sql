CREATE FUNCTION cx.ce_currency() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'currency'; END; $$;
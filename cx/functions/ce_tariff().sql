CREATE FUNCTION cx.ce_tariff() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'tariff'; END; $$;
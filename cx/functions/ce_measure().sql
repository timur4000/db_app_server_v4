CREATE FUNCTION cx.ce_measure() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'measure'; END; $$;
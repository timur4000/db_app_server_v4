CREATE FUNCTION cx.ce_type_day() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'type_day'; END; $$;
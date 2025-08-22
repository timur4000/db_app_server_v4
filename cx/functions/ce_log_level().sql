CREATE FUNCTION cx.ce_log_level() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'log_level'; END; $$;
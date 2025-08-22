CREATE FUNCTION cx.ce_absence() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'absence'; END; $$;
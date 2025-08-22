CREATE FUNCTION cx.ce_hr_cat() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'hr_cat'; END; $$;
CREATE FUNCTION cx.ce_gender() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'gender'; END; $$;
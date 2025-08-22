CREATE FUNCTION cx.ce_lang() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'lang'; END; $$;
CREATE FUNCTION cx.ce_lang_sys() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'lang_sys'; END; $$;
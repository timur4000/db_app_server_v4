CREATE FUNCTION cx.lang_english() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'eng'; END; $$;
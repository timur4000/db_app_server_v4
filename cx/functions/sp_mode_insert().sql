CREATE FUNCTION cx.sp_mode_insert() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'INSERT'; END; $$;
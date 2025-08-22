CREATE FUNCTION cx.sp_mode_cancel() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'CANCEL'; END; $$;
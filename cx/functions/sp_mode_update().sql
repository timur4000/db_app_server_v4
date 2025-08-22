CREATE FUNCTION cx.sp_mode_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'UPDATE'; END; $$;
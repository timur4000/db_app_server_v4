CREATE FUNCTION cx.sp_mode_execute() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'EXECUTE'; END; $$;
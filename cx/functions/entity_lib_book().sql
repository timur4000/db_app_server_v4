CREATE FUNCTION cx.entity_lib_book() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'lib_book'; END; $$;
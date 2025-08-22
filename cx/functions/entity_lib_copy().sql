CREATE FUNCTION cx.entity_lib_copy() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'lib_copy'; END; $$;
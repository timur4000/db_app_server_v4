CREATE FUNCTION cx.entity_mov_transfer() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'mov_transfer'; END; $$;
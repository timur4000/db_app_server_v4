CREATE FUNCTION cx.entity_mov_consumption() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'mov_consumption'; END; $$;
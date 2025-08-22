CREATE FUNCTION cx.entity_mov_arrival() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'mov_arrival'; END; $$;
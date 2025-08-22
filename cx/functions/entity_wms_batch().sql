CREATE FUNCTION cx.entity_wms_batch() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms_batch'; END; $$;
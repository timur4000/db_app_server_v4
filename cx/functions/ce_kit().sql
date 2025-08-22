CREATE FUNCTION cx.ce_kit() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN  /* THIS IS A TYPE of a KIT */  RETURN 'kit'; END; $$;
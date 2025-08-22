CREATE FUNCTION wms.gc_kit_rule() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'wms_kit_rule';
END;
$$;
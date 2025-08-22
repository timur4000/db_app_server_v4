CREATE FUNCTION wms.gc_kit_instance() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'wms_kit';
END;
$$;
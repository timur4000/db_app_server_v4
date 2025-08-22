CREATE FUNCTION wms.gc_main_item() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'wms_item';
END;
$$;
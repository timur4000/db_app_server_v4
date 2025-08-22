CREATE FUNCTION wms.gc_main_batch() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'wms_batch';
END;
$$;
CREATE FUNCTION wms.gc_main_nomen() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'wms_nomen';
END;
$$;
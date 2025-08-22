CREATE FUNCTION wms.gc_main_nomen_agg() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'wms_nomen_agg';
END;
$$;
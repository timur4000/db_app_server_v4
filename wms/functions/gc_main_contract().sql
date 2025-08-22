CREATE FUNCTION wms.gc_main_contract() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN cx.entity_wms_contract();
END;
$$;
CREATE FUNCTION wms.gc_mv_transfer() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN cx.entity_mov_transfer();
END;
$$;
CREATE FUNCTION wms.gc_mv_arrival() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN cx.entity_mov_arrival();
END;
$$;
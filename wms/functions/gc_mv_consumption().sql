CREATE FUNCTION wms.gc_mv_consumption() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN cx.entity_mov_consumption();
END;
$$;
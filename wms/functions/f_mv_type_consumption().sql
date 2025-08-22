CREATE FUNCTION wms.f_mv_type_consumption() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN  
  RETURN 3;
END
$$;
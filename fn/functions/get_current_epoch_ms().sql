CREATE FUNCTION fn.get_current_epoch_ms() RETURNS bigint
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN
  CAST(
  FLOOR(
  (
  EXTRACT
  (

  EPOCH FROM (CURRENT_TIMESTAMP)

  )
  ) * 1000
  ) AS BIGINT);
END;
$$;
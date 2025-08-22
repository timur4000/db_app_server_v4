CREATE FUNCTION fn.get_current_epoch_seconds() RETURNS bigint
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN
  CAST(
  (
  (
  EXTRACT
  (
  EPOCH FROM (CURRENT_TIMESTAMP)
  )
  )
  ) AS BIGINT);
END;
$$;
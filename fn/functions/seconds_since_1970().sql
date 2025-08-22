CREATE FUNCTION fn.seconds_since_1970() RETURNS bigint
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result BIGINT;
  d_current TIMESTAMP := CURRENT_TIMESTAMP;

BEGIN

  v_result := fn.date_diff   ('SECONDS' :: TEXT,   (TIMESTAMP '1970-01-01') :: TIMESTAMP ,   d_current :: TIMESTAMP  );

  RETURN v_result;

END;
$$;
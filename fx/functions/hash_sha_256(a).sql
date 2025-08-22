CREATE FUNCTION fx.hash_sha_256(v_data bytea) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result TEXT := '';

BEGIN


  IF (v_data IS NOT NULL)
    THEN

      v_result := RIGHT(sha256(v_data) :: TEXT, 64);

  END IF;


  RETURN v_result;


END;
$$;
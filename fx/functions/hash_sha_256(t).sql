CREATE FUNCTION fx.hash_sha_256(v_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result TEXT;

BEGIN

  v_result := SUBSTR(digest(v_text, 'sha256') :: TEXT, 3);

  RETURN v_result;

END;
$$;
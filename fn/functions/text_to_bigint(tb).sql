CREATE FUNCTION fn.text_to_bigint(v_string text, v_default bigint) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
x BIGINT;
BEGIN
  x := CAST( v_string AS BIGINT );
  RETURN x;
EXCEPTION WHEN OTHERS THEN
  x := v_default;
  RETURN x;
END;
$$;
CREATE FUNCTION fn.text_to_integer(v_string text, v_default integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
x INTEGER;
BEGIN
  x := CAST( v_string AS INTEGER );
  RETURN x;
EXCEPTION WHEN OTHERS THEN
  x := v_default;
  RETURN x;
END;
$$;
CREATE FUNCTION fx.start_and_end_of_string(v_text text, v_symbols integer) RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN

  RETURN LEFT(v_text, v_symbols) || ' ... ' || RIGHT(v_text, v_symbols);

END;

$$;
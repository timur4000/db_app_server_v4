CREATE FUNCTION fn.bool_to_int(v_arg boolean) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF v_arg         THEN RETURN 1; END IF;
  IF v_arg = FALSE THEN RETURN 0; END IF;
  RETURN NULL;

END;
$$;
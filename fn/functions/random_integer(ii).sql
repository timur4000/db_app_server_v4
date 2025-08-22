CREATE FUNCTION fn.random_integer(v_min integer, v_max integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$

BEGIN

  RETURN trunc(random() * (v_max - v_min + 1) + v_min) :: INTEGER;

END;
$$;
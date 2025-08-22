CREATE FUNCTION fx.day_code(v_day date DEFAULT NULL::date) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE x_date BIGINT := 0;

BEGIN

 v_day  := COALESCE( v_day, CURRENT_DATE );

 x_date :=  fn.date_to_int(v_day) - 20000000;

 RETURN fx.base28(  x_date  );

END;

$$;
CREATE FUNCTION fd.add_hh_mm_ss(v_date date, hh integer, mm integer, ss integer) RETURNS timestamp without time zone
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN

  (

  (

  v_date

  + INTERVAL '1 HOUR' * hh

  + INTERVAL '1 MINUTE' * mm

  + INTERVAL '1 SECOND' * ss

  ) :: TIMESTAMP(3)

  );

END;
$$;
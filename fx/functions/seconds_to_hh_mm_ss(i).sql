CREATE FUNCTION fx.seconds_to_hh_mm_ss(v_seconds integer) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result TEXT;


BEGIN

  v_result := TO_CHAR((v_seconds :: TEXT || ' second') :: INTERVAL, 'HH24:MI:SS');


  RETURN v_result;


END;
$$;
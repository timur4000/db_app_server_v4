CREATE FUNCTION fx.person_name(v_n1 text, v_n2 text DEFAULT ''::text, v_n3 text DEFAULT ''::text) RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN 

  RETURN TRIM( coalesce(v_n1, '') || ' ' || coalesce(v_n2, '') || ' ' || coalesce(v_n3, '') )  ;

END;
$$;
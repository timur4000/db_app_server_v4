CREATE FUNCTION fx.first_non_empty(v_n1 text, v_n2 text DEFAULT ''::text, v_n3 text DEFAULT ''::text, v_n4 text DEFAULT ''::text, v_n5 text DEFAULT ''::text) RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN

  if (coalesce(v_n1, ''::TEXT) != ''::TEXT) then RETURN  v_n1; END if;
  if (coalesce(v_n2, ''::TEXT) != ''::TEXT) then RETURN  v_n2; END if;
  if (coalesce(v_n3, ''::TEXT) != ''::TEXT) then RETURN  v_n3; END if;
  if (coalesce(v_n4, ''::TEXT) != ''::TEXT) then RETURN  v_n4; END if;
  if (coalesce(v_n5, ''::TEXT) != ''::TEXT) then RETURN  v_n5; END if;

  RETURN ''::TEXT;

END;
$$;
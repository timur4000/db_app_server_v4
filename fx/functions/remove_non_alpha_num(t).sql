CREATE FUNCTION fx.remove_non_alpha_num(v_value text) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result TEXT;

BEGIN

  v_result := regexp_replace(v_value, '[^a-z_A-Z0-9]+', '', 'g');
  RETURN v_result;

END;
$$;
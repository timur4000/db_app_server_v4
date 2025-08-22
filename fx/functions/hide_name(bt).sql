CREATE FUNCTION fx.hide_name(v_id_object bigint, v_name text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ( CASE WHEN v_id_object > 0 THEN v_name ELSE ''::TEXT END);
END;
$$;
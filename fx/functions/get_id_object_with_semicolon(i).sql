CREATE FUNCTION fx.get_id_object_with_semicolon(v_id_object integer) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN ';' || COALESCE(v_id_object, 0) || ';';

END;
$$;
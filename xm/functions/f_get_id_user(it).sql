CREATE FUNCTION xm.f_get_id_user(v_id_user integer, v_access_key text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN xm.f_get_id_person(v_id_user, v_access_key);
END;
$$;
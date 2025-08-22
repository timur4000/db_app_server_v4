CREATE FUNCTION xm.f_get_part_of_object_path(v_id_object integer) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE

  v_result TEXT;

BEGIN

  v_result := '%=' :: TEXT || CAST(v_id_object AS TEXT) || '-%' :: TEXT;
  RETURN v_result;

END;
$$;
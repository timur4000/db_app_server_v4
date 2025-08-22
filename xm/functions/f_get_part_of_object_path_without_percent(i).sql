CREATE FUNCTION xm.f_get_part_of_object_path_without_percent(v_id_object integer) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE

  v_result text;

BEGIN

  v_id_object := COALESCE(v_id_object, 0);
  v_result := '=' :: TEXT || CAST(v_id_object AS TEXT) || '-' :: TEXT;
  RETURN v_result;

END;
$$;
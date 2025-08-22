CREATE FUNCTION xm.f_where(v_value_from_table integer, v_value_from_user_request integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN  ( (v_value_from_user_request < 1) OR (v_value_from_user_request > 0 AND v_value_from_table = v_value_from_user_request) );
END;
$$;
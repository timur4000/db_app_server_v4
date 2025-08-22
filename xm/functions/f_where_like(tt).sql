CREATE FUNCTION xm.f_where_like(v_value_from_table text, v_value_from_user_request text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN  
  ( 
  
  (v_value_from_user_request = '') 
  OR 
  (
    v_value_from_user_request != '' 
    AND 
    v_value_from_table ILIKE ('%' || v_value_from_user_request || '%')
  ) 
  
  );

END;
$$;
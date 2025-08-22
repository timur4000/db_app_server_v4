CREATE FUNCTION xm.f_json_int8(v_var text, v_json text) RETURNS bigint
    LANGUAGE plpgsql
    AS $$  
begin  return xm.f_json_bigint(v_var, 0, v_json);  end;
$$;
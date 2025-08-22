CREATE FUNCTION xm.f_json_int4(v_var text, v_default integer, v_json text) RETURNS integer
    LANGUAGE plpgsql
    AS $$  
begin  return xm.f_json_integer(v_var, v_default, v_json);  end;
$$;
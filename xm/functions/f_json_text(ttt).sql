CREATE FUNCTION xm.f_json_text(v_var text, v_default text, v_json text) RETURNS text
    LANGUAGE plpgsql
    AS $$  
begin  return xm.f_json_string(v_var, v_default, v_json);  end;
$$;
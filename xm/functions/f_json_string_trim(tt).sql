CREATE FUNCTION xm.f_json_string_trim(v_var text, v_json text) RETURNS text
    LANGUAGE plpgsql
    AS $$

begin

  return xm.f_json_string_trim(v_var, ''::TEXT, v_json);

end;
$$;
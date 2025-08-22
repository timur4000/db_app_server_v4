CREATE FUNCTION xm.f_json_int_as_boolean(v_var text, v_default integer, v_json text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$  

begin  
   return  fb.convert_integer_to_boolean( xm.f_json_integer(v_var, v_default, v_json)  );  
end;

$$;
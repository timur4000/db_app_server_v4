CREATE FUNCTION xm.f_json_nn_int4(v_var text, v_json text) RETURNS integer
    LANGUAGE plpgsql
    AS $$  
begin  RETURN  fn.non_negative(  xm.f_json_integer(v_var, 0, v_json) );    end;
$$;
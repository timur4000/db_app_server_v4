CREATE FUNCTION xm.f_json_nn_int8(v_var text, v_json text) RETURNS bigint
    LANGUAGE plpgsql
    AS $$  
begin  RETURN  fn.non_negative(  xm.f_json_bigint(v_var, 0, v_json) );    end;
$$;
CREATE FUNCTION xn.f_get_bool_value(v_id_par text, v_value_if_null boolean DEFAULT NULL::boolean) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ 
DECLARE
    x_result BOOLEAN;
BEGIN 
    select ( value_integer != 0 ) INTO x_result from xm.a_parameter where UPPER(TRIM(id_parameter)) ilike UPPER(TRIM(v_id_par)) LIMIT 1;
    RETURN COALESCE(x_result, v_value_if_null);
END;
$$;
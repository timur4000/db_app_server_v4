CREATE FUNCTION xn.f_get_int8_value(v_id_par text, v_value_if_null bigint DEFAULT NULL::bigint) RETURNS bigint
    LANGUAGE plpgsql
    AS $$ 
DECLARE
    x_result BIGINT;
BEGIN 
    select value_integer INTO x_result from xm.a_parameter where UPPER(TRIM(id_parameter)) = UPPER(TRIM(v_id_par)) LIMIT 1;
    RETURN COALESCE(x_result, v_value_if_null);
END;
$$;
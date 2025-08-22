CREATE FUNCTION xn.f_get_int4_value(v_id_par text, v_value_if_null integer DEFAULT NULL::integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$ 
DECLARE
    x_result_1 BIGINT;
    x_result_2 INTEGER;
BEGIN 
    select value_integer INTO x_result_1 from xm.a_parameter where UPPER(TRIM(id_parameter)) = UPPER(TRIM(v_id_par)) LIMIT 1;
    
    IF x_result_1 IS NULL THEN RETURN v_value_if_null; END IF;

    IF x_result_1 >  2147483647 THEN RETURN (2147483647)::INTEGER;  END IF;
    IF x_result_1 < -2147483648 THEN RETURN (-2147483648)::INTEGER; END IF;

    x_result_2 := (x_result_1)::INTEGER;
    
    RETURN COALESCE(x_result_2, v_value_if_null);
END;
$$;
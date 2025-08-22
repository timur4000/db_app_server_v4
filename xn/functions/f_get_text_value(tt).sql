CREATE FUNCTION xn.f_get_text_value(v_id_par text, v_value_if_null text DEFAULT NULL::text) RETURNS text
    LANGUAGE plpgsql
    AS $$ 
DECLARE
    x_result TEXT;
BEGIN 
    select value_string INTO x_result from xm.a_parameter where UPPER(TRIM(id_parameter)) = UPPER(TRIM(v_id_par)) LIMIT 1;
    RETURN COALESCE(x_result, COALESCE(v_value_if_null, ''::TEXT));
END;
$$;
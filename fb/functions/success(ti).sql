CREATE FUNCTION fb.success(v_return_code_as_json text, v_default_number integer DEFAULT '-1'::integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

DECLARE

  x_result BOOLEAN := FALSE;

BEGIN

  x_result := ( xm.f_json_integer('Number', v_default_number, v_return_code_as_json) = 0 );

  RETURN x_result;

END;
$$;
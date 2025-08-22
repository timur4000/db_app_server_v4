CREATE FUNCTION xm.f_return_code_error(v_return_code text, treat_null_as_false boolean DEFAULT false) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

DECLARE  ---- Функция вернёт TRUE если  v_return_code  содержит валидный JSON object "ReturnCode" и этот объект содержит ошибку ----

  x_result BOOLEAN := FALSE;

BEGIN

 
  IF v_return_code IS NULL THEN RETURN (CASE WHEN treat_null_as_false THEN FALSE ELSE NULL END); END IF;

  x_result :=
               v_return_code LIKE '%"Number":%'   AND
               v_return_code LIKE '%"IdObject":%' AND
               v_return_code LIKE '%"Message":%'  AND
               v_return_code LIKE '%"Request":%'  AND
               v_return_code LIKE '%"Note":%'     AND
               v_return_code LIKE '%"Comment":%';
            
  IF x_result = FALSE THEN RETURN (CASE WHEN treat_null_as_false THEN FALSE ELSE NULL END); END IF;

  x_result := ( xm.f_json_int4('Number', 0, v_return_code) != 0 );

  RETURN x_result;

END; $$;
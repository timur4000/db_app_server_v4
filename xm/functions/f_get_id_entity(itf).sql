CREATE FUNCTION xm.f_get_id_entity(v_id_entity integer, v_code_entity text, throw_exception_if_entity_is_not_found boolean DEFAULT false) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_result INTEGER := 0;   x_error TEXT := ''::TEXT;
BEGIN

v_id_entity   := COALESCE(v_id_entity,          0);
v_code_entity := TRIM(COALESCE(v_code_entity, ''::TEXT));


SELECT 
id_entity 
INTO v_result 
FROM xm.a_entity 
WHERE 
(id_entity = v_id_entity AND v_id_entity > 0 AND v_code_entity = ''::TEXT)
OR
(f_code = v_code_entity  AND v_code_entity != ''::TEXT);

v_result := COALESCE(v_result, 0);

IF v_result < 1 AND throw_exception_if_entity_is_not_found THEN
  v_result := -1;
  x_error  := 'Function "xm"."f_get_id_entity" reports error: the object type specified in the function arguments was not found in the entity table! Argument values: v_id_entity = ' || v_id_entity::TEXT || '; v_code_entity = ' || v_code_entity;
  RAISE  EXCEPTION '%', x_error;
END IF;

RETURN v_result;

END;
$$;
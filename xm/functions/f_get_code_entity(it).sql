CREATE FUNCTION xm.f_get_code_entity(v_id_entity integer, v_code_entity text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_result TEXT := ''::TEXT;
BEGIN

v_id_entity   := COALESCE(v_id_entity,          0);
v_code_entity := TRIM(COALESCE(v_code_entity, ''::TEXT));

SELECT 
f_code 
INTO v_result 
FROM xm.a_entity 
WHERE 
(id_entity = v_id_entity AND v_id_entity > 0 AND v_code_entity = ''::TEXT)
OR
(f_code = v_code_entity  AND v_code_entity != ''::TEXT);

RETURN COALESCE(v_result, ''::TEXT);

END;
$$;
CREATE FUNCTION xm.f_get_id_entity(v_code_entity text, throw_exception_if_entity_is_not_found boolean DEFAULT false) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN

RETURN xm.f_get_id_entity(0, v_code_entity, throw_exception_if_entity_is_not_found);

END;
$$;
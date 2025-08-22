CREATE FUNCTION xm.f_get_id_person_from_json(v_json text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
      v_result integer := xm.f_json_nn_int4('IdPerson', v_json); 
BEGIN 
      IF v_result < 1 THEN v_result := xm.f_json_nn_int4('IdUser', v_json);  END IF;
      RETURN  v_result;
END;
$$;
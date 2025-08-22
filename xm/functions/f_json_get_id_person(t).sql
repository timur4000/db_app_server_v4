CREATE FUNCTION xm.f_json_get_id_person(v_json text) RETURNS integer
    LANGUAGE plpgsql
    AS $$  
BEGIN  
      RETURN "xm"."f_get_id_person_from_json"(v_json);
end;
$$;
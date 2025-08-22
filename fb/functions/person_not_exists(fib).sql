CREATE FUNCTION fb.person_not_exists(allow_zero_id boolean, v_id_person integer, v_id_reg bigint DEFAULT 0) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN   
      RETURN ( NOT fb.person_exists(allow_zero_id, v_id_person, v_id_reg) ); 
END;
$$;
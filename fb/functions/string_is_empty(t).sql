CREATE FUNCTION fb.string_is_empty(v_text text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

BEGIN

   RETURN ( v_text IS NULL OR TRIM(v_text) = ''::TEXT );
   
END;
$$;
CREATE FUNCTION fb.file_is_abandoned(v_id_file bigint) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

BEGIN

  RETURN (NOT fb.file_is_referenced_by_attachment(v_id_file)) ;
    
END; 
 $$;
CREATE FUNCTION fb.file_is_referenced_by_attachment(v_id_file bigint) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

BEGIN

  RETURN EXISTS(SELECT * FROM xm.t_file_attachment WHERE id_file = v_id_file);
    
END; 
 $$;
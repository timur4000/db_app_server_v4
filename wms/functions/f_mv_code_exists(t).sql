CREATE FUNCTION wms.f_mv_code_exists(v_code_movement text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN   

  /* Существует ли объект с таким же кодом */
  return exists
    (
    select * from wms.mv_main 
    where
    
          f_code = v_code_movement
          
          and
          
          v_code_movement != ''
          
    );   
  
END
$$;
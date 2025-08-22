CREATE FUNCTION wms.f_mv_code_exists(v_id_mov bigint, v_code_movement text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN   
  /* Существует ли объект с таким же кодом (в случае задания v_id_mov ищем по всем объектам, у которых id_mov != v_id_mov) */
  return exists
    (
    select * from wms.mv_main 
    where
    
          f_code = v_code_movement
          
          and
          
          v_code_movement != ''
          
          and
          (
              (v_id_mov <= 0)
              OR 
              (v_id_mov > 0 and id_mov != v_id_mov)
          )
    );   
  
END
$$;
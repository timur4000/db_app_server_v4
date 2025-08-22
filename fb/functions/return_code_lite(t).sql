CREATE FUNCTION fb.return_code_lite(v_data text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

BEGIN

  RETURN 
    
  (  
  
   v_data LIKE '{%' AND v_data LIKE '%}' AND
   v_data LIKE '%"Number":%'   AND
   v_data LIKE '%"IdObject":%' AND
   v_data LIKE '%"Message":%'  AND
   v_data LIKE '%"Note":%'     AND
   v_data LIKE '%"Comment":%'

  );

END; 
 $$;
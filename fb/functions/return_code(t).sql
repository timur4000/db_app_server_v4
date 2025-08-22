CREATE FUNCTION fb.return_code(v_data text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

BEGIN

  RETURN 
    
  (  
  
   v_data LIKE '{"Number":%,"IdObject":%,"IdEvent":%,"Message":%,"Note":%,"Request":%,"Comment":%,"DateCreate":%,"Package":%}'

  );

END; 
 $$;
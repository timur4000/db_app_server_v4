CREATE FUNCTION xm.f_request_mode_insert_or_update(v_request text, v_default text DEFAULT 'INSERT'::text) RETURNS text
    LANGUAGE plpgsql
    AS $$  
declare 

   v_result text ; 
   
BEGIN

 v_result := UPPER( xm.f_json_text('TypeRequest', v_request) ); 
 
 if (POSITION('UPDATE' IN v_result) > 0) THEN 

 v_result = 'UPDATE'; 

 ELSE 

 v_result := v_default;

 end if;

 return v_result;
 
end;
$$;
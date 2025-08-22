CREATE FUNCTION xm.f_request_mode_execute_or_cancel(v_request text, v_default text DEFAULT 'EXECUTE'::text) RETURNS text
    LANGUAGE plpgsql
    AS $$  
declare 

   v_result text ; 
   
BEGIN

 v_result := UPPER( xm.f_json_text('TypeRequest', v_request) ); 
 
 if (POSITION('CANCEL' IN v_result) > 0) THEN 

 v_result = 'CANCEL'; 

 ELSE 

 v_result := v_default;

 end if;

 return v_result;
 
end;
$$;
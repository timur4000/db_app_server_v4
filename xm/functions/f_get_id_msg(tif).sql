CREATE FUNCTION xm.f_get_id_msg(v_code_msg text, v_id_msg_default integer DEFAULT 0, b_error boolean DEFAULT false) RETURNS integer
    LANGUAGE plpgsql
    AS $$
declare 

  v_result  INTEGER := 0;
   
begin


 v_code_msg := TRIM(COALESCE(v_code_msg, ''::TEXT));

 SELECT id_msg  INTO v_result  FROM xm.a_message  WHERE TRIM(f_code) = v_code_msg;
     
 v_result := COALESCE(v_result, v_id_msg_default);
 v_result := COALESCE(v_result, 0);

 if v_result = 0 then
     v_result := COALESCE(v_id_msg_default, 0);
 end if;

 if v_result = 0 AND b_error then
     v_result := 60015;
 end if;
 
 RETURN v_result;


EXCEPTION WHEN OTHERS THEN
    
   if v_result = 0 AND b_error then
     v_result := 60015;
   end if;

   RETURN(v_result, 60015);

end;
$$;
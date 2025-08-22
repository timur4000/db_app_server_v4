CREATE FUNCTION xm.f_json_num4(v_var text, v_json text) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
declare 

   x_text    text; 
   v_result  numeric(19,4);
   v_default numeric(19,4) := 0;
   
BEGIN

   x_text   := trim(both '[]' from v_json);
   x_text   := json_extract_path_text(x_text::json, v_var); 
 
   v_result := CAST     ( x_text    AS numeric(19,4)  );
   v_result := COALESCE ( v_result, v_default         );
 
   return v_result;   

EXCEPTION WHEN OTHERS THEN
   
   return v_default;
 
END;
$$;
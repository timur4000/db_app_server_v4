CREATE FUNCTION xm.f_json_timestamp(v_var text, v_default timestamp without time zone, v_json text) RETURNS timestamp without time zone
    LANGUAGE plpgsql
    AS $$
declare 

   x_text text; 
   v_result timestamp(3);
   
begin

 x_text := trim(both '[]' from v_json);
 x_text := json_extract_path_text(x_text::json, v_var);  
 
 ---- x_text := REPLACE(x_text, 'T', ' ');
 ---- v_result := to_timestamp(x_text, 'YYYY-MM-DD HH24:MI:SS');
 
 v_result := CAST(x_text as TIMESTAMP(3));
 

 v_result := COALESCE(v_result, v_default);

 return v_result;   

 EXCEPTION WHEN OTHERS THEN
   return v_default;
 
end;
$$;
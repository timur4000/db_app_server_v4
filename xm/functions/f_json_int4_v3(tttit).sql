CREATE FUNCTION xm.f_json_int4_v3(v_var1 text, v_var2 text, v_var3 text, v_default integer, v_json text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
declare 

   x_text   text; 
   v_result integer;
   
BEGIN

 v_json    := trim(both '[]' from v_json);

 x_text    := json_extract_path_text(v_json::json, v_var1);   

 IF x_text IS NULL THEN
    x_text := json_extract_path_text(v_json::json, v_var2); 
 END IF; 

 IF x_text IS NULL THEN
    x_text := json_extract_path_text(v_json::json, v_var3); 
 END IF; 

 v_result := CAST(x_text as INTEGER);

 v_result := COALESCE(v_result, v_default);
 
 return v_result;   

 EXCEPTION WHEN OTHERS THEN
   
   return v_default;
 
end;
$$;
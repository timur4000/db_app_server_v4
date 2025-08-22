CREATE FUNCTION xm.f_json_string(v_var text, v_default text, v_json text) RETURNS text
    LANGUAGE plpgsql
    AS $$
declare 

   result text; 
   
begin

 result := trim(both '[]' from v_json);
 result := json_extract_path_text(result::json, v_var);  
 return COALESCE(TRIM(result), v_default);   

 EXCEPTION WHEN OTHERS THEN
 return v_default;
 
end;
$$;
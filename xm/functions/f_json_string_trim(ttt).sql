CREATE FUNCTION xm.f_json_string_trim(v_var text, v_default text, v_json text) RETURNS text
    LANGUAGE plpgsql
    AS $$
declare 

   result text; 
   
begin

 result := trim(both '[]' from v_json);
 result := json_extract_path_text(result::json, v_var);  
 return TRIM( fx.remove_multiple_spaces( COALESCE(result, v_default) ));   

 EXCEPTION WHEN OTHERS THEN
 return v_default;
 
end;
$$;
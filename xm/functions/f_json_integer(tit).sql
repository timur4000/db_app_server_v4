CREATE FUNCTION xm.f_json_integer(v_var text, v_default integer, v_json text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
declare 

   x_text text; 
   v_result integer;
   
begin

 x_text := trim(both '[]' from v_json);
 x_text := json_extract_path_text(x_text::json, v_var);   
 v_result := CAST(x_text as INTEGER);

 v_result := COALESCE(v_result, v_default);
 
 return v_result;   

 EXCEPTION WHEN OTHERS THEN
   
   return v_default;
 
end;
$$;
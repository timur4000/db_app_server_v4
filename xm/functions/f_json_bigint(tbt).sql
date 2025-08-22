CREATE FUNCTION xm.f_json_bigint(v_var text, v_default bigint, v_json text) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
declare 

   x_text text; 
   v_result bigint;
   
begin

 x_text := trim(both '[]' from v_json);
 x_text := json_extract_path_text(x_text::json, v_var);   
 v_result := CAST(x_text as BIGINT);

 v_result := COALESCE(v_result, v_default);
 
 return v_result;   

 EXCEPTION WHEN OTHERS THEN
   
   return v_default;
 
end;
$$;
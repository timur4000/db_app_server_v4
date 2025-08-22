CREATE FUNCTION xm.f_json_string_add_percent(v_var text, v_default text, v_json text) RETURNS text
    LANGUAGE plpgsql
    AS $$
declare 

   result text; 
   
begin

 result := trim(both '[]' from v_json);
 result := json_extract_path_text(result::json, v_var);  
 result := xm.f_replace_multiple_spaces( COALESCE(result, v_default) );   

 IF ( result != '' ) AND ( result ~* '[[:alpha:]]' )  OR  ( result ~* '[0-9]') THEN ---- Если result содержит букву или цифру то добавим проценты ----
    result := '%' || result || '%';
 END IF;

 RETURN result;

 EXCEPTION WHEN OTHERS THEN
 return v_default;
 
end;
$$;
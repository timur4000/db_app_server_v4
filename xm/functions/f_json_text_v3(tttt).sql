CREATE FUNCTION xm.f_json_text_v3(v_var1 text, v_var2 text, v_var3 text, v_json text) RETURNS text
    LANGUAGE plpgsql
    AS $$  ---- Пытаемся прочитать данные из одной переменной используя два различных названия поля (приоритет за первым аргументом) ---- 
declare 

   v_result text; 
   
BEGIN

 v_json := trim(both '[]' from v_json);

 v_result := json_extract_path_text(v_json::json, v_var1); 
 
 IF v_result IS NULL THEN
    v_result := json_extract_path_text(v_json::json, v_var2); 
 END IF; 

 IF v_result IS NULL THEN
    v_result := json_extract_path_text(v_json::json, v_var3); 
 END IF; 

 return COALESCE(TRIM(v_result), ''::TEXT);   

 EXCEPTION WHEN OTHERS THEN

 return ''::TEXT;
 
end;
$$;
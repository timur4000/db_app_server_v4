CREATE FUNCTION xm.f_json_boolean(v_var text, v_default boolean, v_json text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
declare 

   x_text text; 
   v_result boolean;
   
begin

 x_text := trim(both '[]' from v_json);
 x_text := json_extract_path_text(x_text::json, v_var);
 x_text := TRIM(x_text);
 
 IF (fb.is_non_negative_numeric(x_text)) THEN
    ---- Если пользователь отправил целое неотрицательное число вместо значения TRUE или FALSE,       тогда вернём FALSE если число рввно нулю, иначе вернём TRUE ----
    RETURN ( x_text != '0' );
 END IF;

 v_result := CAST(x_text as BOOLEAN);

 v_result := COALESCE(v_result, v_default);
 
 return v_result;   

 EXCEPTION WHEN OTHERS THEN
   
   return v_default;
 
end;
$$;
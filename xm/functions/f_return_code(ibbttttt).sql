CREATE FUNCTION xm.f_return_code(v_number integer, v_id_object bigint DEFAULT 0, v_id_event bigint DEFAULT 0, v_msg text DEFAULT ''::text, v_note text DEFAULT ''::text, v_request text DEFAULT ''::text, v_package text DEFAULT ''::text, v_comment text DEFAULT ''::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
  
DECLARE
   v_result_json_text text ;
begin

 v_number    := COALESCE(v_number,      0);
 v_id_object := COALESCE(v_id_object,   0);
 v_id_event  := COALESCE(v_id_event ,   0);

 v_msg       := COALESCE(v_msg,  ''::TEXT);
 v_note      := COALESCE(v_note, ''::TEXT);

 v_request   := TRIM( COALESCE(v_request, ''::TEXT) );
 
 /*
 v_package   := TRIM( COALESCE(v_package, ''::TEXT) );
 
 if ( v_package = '' ) THEN 
  v_package := '[]';
 END IF;
 */

 v_package := '[]'::TEXT; ---- DEPRECATED variable. This argument always returns empty JSON collection ----
 
 IF LENGTH(v_request) > 5000 THEN
	v_request := LEFT(v_request, 4900) || ' ... (the string is too long, truncated by the database server)';
 END IF;
 
 
 -------- v_request := regexp_replace(v_request, E'[\\n\\r]+', ' ', 'g' ); ------- Убрать все переносы строк ------
 
 IF v_number > 0 AND LENGTH(TRIM(v_msg)) = 0 AND EXISTS(Select * FROM xm.a_message WHERE id_msg = v_number) THEN
 
    SELECT f_code INTO v_msg FROM xm.a_message WHERE id_msg = v_number;
    v_msg := COALESCE(v_msg,  ''::TEXT);
 
 END IF;
 


 v_result_json_text := json_agg(query1)

 FROM 

 ( 

   SELECT 
  
   v_number       as "Number", 
  
   v_id_object    as "IdObject", 

   v_id_event     as "IdEvent", 
  
   v_msg          as "Message", 
  
   v_note         as "Note",
	 
   v_request      AS "Request",
  
   v_comment      AS "Comment",
   
   CURRENT_TIMESTAMP    AS "DateCreate", ---- Дата создания объекта ReturnCode ---- 
	 
   v_package            AS "Package"     ---- This field is deprecated and should be removed ----

 ) query1;
   
 v_result_json_text := trim(leading '[' from (trim(trailing ']' from v_result_json_text)));

 ---- В конец строки вставим ещё одно поле:  Data,   это поле содержит пустую коллекцию JSON ----

 v_result_json_text := (trim(trailing '}' from v_result_json_text)) || ',"Data":[]}';

 ---- В дальнейшем поле Data можно пополнять данными (можно добавить одну или несколько коллекций) с помощью функции xm.f_return_code_add  ----
 
 return v_result_json_text;

END;
$$;
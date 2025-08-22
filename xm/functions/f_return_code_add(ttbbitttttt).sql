CREATE FUNCTION xm.f_return_code_add(v_rc text, v_collection text, v_id_row bigint DEFAULT 0, v_id_group bigint DEFAULT 0, v_error integer DEFAULT 0, v_code text DEFAULT ''::text, v_type text DEFAULT ''::text, v_name text DEFAULT ''::text, v_msg text DEFAULT ''::text, v_note text DEFAULT ''::text, v_comment text DEFAULT ''::text) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE ---- Добавить коллекцию v_collection (с дополнительными данными) к объекту ReturnCode ----

  x_rc        JSONB;
  x_json      TEXT := ''::TEXT;
  x_records   INTEGER := 0;
  x_json_data JSONB;

BEGIN

    v_collection := fx.check_collection_is_not_null(v_collection);

    BEGIN
     x_json_data  := v_collection::jsonb;
    EXCEPTION WHEN OTHERS THEN 
     v_collection := '[]';
     x_json_data  := v_collection::jsonb;
    END;

   
    IF jsonb_typeof(x_json_data) = 'array' THEN
        x_records := jsonb_array_length(x_json_data);
    ELSE
        v_collection := '[]';
    END IF;

 x_json :=  json_agg(query1) 

 FROM 

 ( 

   SELECT 
  
   v_id_row    as "IdRow", 
  
   v_id_group  as "IdGroup", 

   v_code      as "CodeGroup", 
   v_type      as "TypeGroup", 
   v_name      as "NameGroup", 

   x_records   as "NumberOfRecords",
   
   v_error     as "ErrorCode", 
   v_msg       as "Message", 
   v_note      as "Note",	   
   v_note      AS "Comment"
  	      
 ) query1;


 x_json := SUBSTRING(x_json FROM 2 FOR LENGTH(x_json) - 3) || ',"Items":' || v_collection || '}';

 ---- Теперь осталось только внедрить x_json в строковую переменную v_rc ----

    if (COALESCE(v_rc, ''::TEXT) = ''::TEXT) THEN
      v_rc := xm.f_return_code(0, 0, 0);
    END IF;
    
    x_rc := v_rc::jsonb;

    ---- Append new items to the "Data" array ----
    x_rc := jsonb_set
    (
        x_rc,
        '{Data}',
        (COALESCE(x_rc->'Data', '[]'::jsonb) || (x_json::JSONB))
    );


    x_json := x_rc::text;

 RETURN( x_json );

END 
$$;
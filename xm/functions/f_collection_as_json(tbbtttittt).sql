CREATE FUNCTION xm.f_collection_as_json(v_data text DEFAULT NULL::text, v_id_group bigint DEFAULT NULL::bigint, v_id_row bigint DEFAULT NULL::bigint, v_code text DEFAULT NULL::text, v_type text DEFAULT NULL::text, v_name text DEFAULT NULL::text, v_error_code integer DEFAULT NULL::integer, v_msg text DEFAULT NULL::text, v_note text DEFAULT NULL::text, v_comment text DEFAULT NULL::text) RETURNS text
    LANGUAGE plpgsql
    AS $$	
DECLARE 

v_number_of_records INT;
v_result            TEXT;

BEGIN     ---- Стандарт: коллекция объектов; список объектов содержится в поле "Items" ----


  IF LEFT(v_data, 1) != '[' OR RIGHT(v_data, 1) != ']' THEN
     v_data := '[]';
  END IF;

  v_error_code      := COALESCE(v_error_code,    0);
  v_id_group        := COALESCE(v_id_group,      0);
  v_id_row          := COALESCE(v_id_row,        0);
  v_data            := COALESCE(v_data,       '[]');

  v_number_of_records  := JSON_ARRAY_LENGTH(v_data::JSON);

  v_type    := COALESCE(v_type, 'unknown');
  v_code    := COALESCE(v_code, 'unknown');
  v_name    := COALESCE(v_name, 'unknown');

  v_msg     := COALESCE(v_msg,     '');
  v_note    := COALESCE(v_note,    '');
  v_comment := COALESCE(v_comment, '');

  v_result :=
  
  '{"IdRow":'::TEXT              || v_id_row::TEXT             || ---- ID строки
  ',"IdGroup":'::TEXT            || v_id_group::TEXT           || ---- ID группы
  ',"NumberOfRecords":'::TEXT    || v_number_of_records::TEXT  || ---- Число записей в поле Items  
  ',"ErrorCode":'::TEXT          || v_error_code::TEXT         || ---- Код ошибки (если ноль то ошибки нет)

  ',"CodeGroup":"'   || v_code   || ---- Строковый код группы
  '","TypeGroup":"'  || v_type   || ---- Строковый тип группы
  '","NameGroup":"'  || v_name   || ---- Наименование группы
   

  '","Message":"'    || v_msg      || ---- Сообщение
  '","Note":"'       || v_note     || ---- Примечание
  '","Comment":"'    || v_comment  || ---- Комментарий

  '","Items":'       || v_data     || ---- Коллекция объектов
  
  '}'; ---- Это один объект, который в поле Items содержит коллекцию других объектов ( на клиенте это generic class GroupOfItem<T> ) ----

 
  RETURN COALESCE( v_result, '{}');

END;
$$;
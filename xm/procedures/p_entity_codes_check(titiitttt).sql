CREATE PROCEDURE xm.p_entity_codes_check(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;

 x_proc        TEXT     := 'xm.p_entity_codes_check'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_list_json        TEXT; ---- Список кодов сущностей в формате JSON.                   Пример: '["category","position","gender"]'
 z_list_comma       TEXT; ---- Список кодов сущностей в формате Comma separated string. Пример: 'category,position,gender'
 b_user_send_data   BOOLEAN := false;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_list_json  := xm.f_json_string_trim ('ListOfCodes',               x_empty, v_req);
z_list_comma := xm.f_json_string_trim ('ListOfCodesCommaSeparated', x_empty, v_req);

---------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------

/*
CALL xm.p_debug(-1, z_empty, z_empty);

CALL xm.p_debug(1, 'z_list_json',   z_list_json);

CALL xm.p_debug(1, 'z_list_comma',  z_list_comma);
*/

---------------------------------------------------------------------------------------------------------------------------------------------------------

IF b_user_send_data = FALSE AND z_list_comma != x_empty THEN

  x_pak := json_agg(query1)
   FROM
     (
       SELECT a.code_entity FROM
         (
           SELECT DISTINCT (code_entity::TEXT) as code_entity FROM UNNEST( string_to_array(z_list_comma, ',')) as code_entity
         ) a
         LEFT JOIN (select * from xm.a_entity where f_code not in ('unknown', 'entity', 'classifier')) b ON a.code_entity = b.f_code
       WHERE
         b.f_code IS NULL
         AND
         a.code_entity NOT IN ('unknown', 'entity', 'classifier')
     ) query1;

  b_user_send_data := TRUE;

END IF;




/* Список текстовых идентификаторов сущностей (из запроса клиента), которые не были найдены в таблице сущностей Базы Данных */

IF b_user_send_data = FALSE AND z_list_json != x_empty THEN

  x_pak := json_agg(query1)
   FROM
     (
       SELECT a.code_entity FROM
         (
           SELECT code_entity FROM jsonb_array_elements_text(z_list_json::jsonb) AS code_entity
         ) a
         LEFT JOIN (select * from xm.a_entity where f_code not in ('unknown', 'entity', 'classifier')) b ON a.code_entity = b.f_code
       WHERE 
         b.f_code IS NULL
         AND
         a.code_entity NOT IN ('unknown', 'entity', 'classifier')
     ) query1;

  b_user_send_data := TRUE;

END IF;

x_pak := COALESCE(x_pak, '[]');

IF b_user_send_data = FALSE THEN
  x_msg    := 'The client did not send any data for verification';
  x_note   := 'The data verification was not performed';
  o_error  := 0;
  o_res    := xm.f_return_code(o_error, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


IF x_pak IS NOT NULL AND x_pak != '[]' AND LENGTH(x_pak) > 2 THEN
  x_msg  := 'Incorrect entity codes were detected';
  x_note := '';
  o_error := 60037;
END IF;

o_res  := xm.f_return_code     (o_error, 0, 0, x_msg, x_note, v_req, x_empty, x_com);

IF o_error != 0 AND x_pak != '[]' AND LENGTH(x_pak) > 2 THEN
   o_res  := xm.f_return_code_add (o_res, x_pak, 1, 1, o_error, 'List of entity codes','List of entity codes', 'Unrecognized entities');
END IF;



/* =================================================================================================================================================== */
EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person => i_invoker,
  v_id_lang   => 0,
  v_id_msg    => o_error,

  v_id_log_level => cn.log_level_error(),
  v_id_entity    => 0,
  v_id_object    => 0,
  v_id_reg       => 0,

  v_code_entity  => x_empty,
  v_code_object  => x_empty,
  v_code_lang    => x_empty,
  v_name_object  => x_empty,
  v_desc_object  => x_empty,
  v_prop_object  => x_empty,
  v_text_event   => x_msg,
  v_note_event   => x_empty,
  v_code_request => v_code,

  v_request      => v_req,
  v_module       => x_proc,

  v_state        => x_state,
  v_exc          => x_exc,
  v_table        => x_table,
  v_id_event     => x_id_event
  );

 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$$;
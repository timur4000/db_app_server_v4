CREATE PROCEDURE xm.p_access_key_verify(INOUT o_res text, INOUT o_error integer, IN v_info text, IN v_access_key text, IN v_address_server text, IN v_address_client text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_req         TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_user     INTEGER  := 0;

 x_id_event    BIGINT;
 x_proc        TEXT     := 'xm.p_access_key_verify'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_access_key_exists		BOOLEAN := FALSE;

 x_rc                   INTEGER := 0;
 x_ban  				        INTEGER := 0; /* Количество минут, на которые нужно забанить клиента */
 x_id_status            INTEGER := 0;

 x_json                 TEXT    := v_access_key;
 x_user_login           TEXT    := '';
 x_admin_login          TEXT    := xn.text_sys_builtin_administrator();
 x_date_key             xm.sc_access.d_create%TYPE;

BEGIN
  
/* =================================================================================================================================================== */

/*
Процедура выдаст ReturnCode

= 0 Если указан правильный APIKEY срок действия которого не закончен;
= 1 Если указан правильный APIKEY срок действия которого закончен;
= 2 Если указан неправильный APIKEY;

И любой другой ReturnCode при обнаружении какой либо ошибки; В поле IdObject данная процедура вернёт id пользователя (владельца ключа ACCESS KEY);
*/





v_access_key := TRIM(v_access_key);
x_rc         := ABS(xm.f_access_key(v_access_key, v_address_server, v_address_client));


IF x_rc >= 2 THEN ---- Ошибка! Ключ не найден в таблице ключей ----
  
  IF (v_access_key = xn.text_sys_developer_access_key_for_testing() AND (LENGTH(v_access_key) >= 16) ) THEN
    ---- Может быть это ключ разработчика, предназначенный для тестирования API ? ----
    x_id_user := xm.f_get_builtin_admin_id_person();
  END IF;
  
  IF x_id_user > 0 THEN
    ---- Да, это ключ разработчика и x_id_user теперь равен идентификатору встроенного администратора системы ----
    x_rc := 0;
  END IF;
  
END IF;

IF x_rc >= 2 THEN -- ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ --

  o_error   := 60004;
  x_msg     := 'Client=' || v_address_client;
  x_note    := 'Server=' || v_address_server || '; AccessKey=' || v_access_key;

  /*-----------------------------------------------------------------------------------------------------------------------------------------------------*/

  SELECT id_person, k_access INTO x_id_user, x_com FROM xm.sc_access WHERE k_access = v_access_key AND fn.date_diff('hour', d_create, d_current) < 25;

  x_id_user := COALESCE(x_id_user,   0);
  x_com     := COALESCE(x_com, x_empty);
  
  IF x_id_user IS NULL THEN
    RAISE EXCEPTION 'ERROR! Argument [id user] is NULL!';
  END IF;
  
  x_access_key_exists := ( x_id_user > 0 ) AND ( x_com = v_access_key );

  /*-----------------------------------------------------------------------------------------------------------------------------------------------------*/


  IF x_access_key_exists = FALSE THEN
    CALL xm.p_unauthorized_access (o_res => x_json, o_error => o_error, v_info => v_info, v_address_server => v_address_server, v_address_client => v_address_client);
    x_ban = xm.f_json_integer('IdObject', 0, x_json);
  END IF;

  IF x_ban > 0 THEN
    x_com := 'Client IP address has been added to the ban list';
  END IF;

  IF x_access_key_exists = FALSE THEN
    o_error := 60004; x_msg := 'Wrong access key'; x_note := 'WRONG';
    o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, x_empty, x_pak, x_com);
  RETURN; END IF;

END IF; -- ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ --

IF x_rc >= 2 AND x_access_key_exists THEN
   x_rc := 1;
END IF;

/*******************************************************************************************************************************************************/
IF x_rc = 1 THEN

  o_error := 60003; x_msg := 'Access key expired'; x_note := 'EXPIRED';
  SELECT d_create INTO x_date_key FROM xm.sc_access WHERE k_access = v_access_key;
  x_com := fx.datetime_to_string(x_date_key);
  o_res = xm.f_return_code(o_error, 0, 0,x_msg, x_note, x_empty, x_pak, x_com);

RETURN; END IF;
/*******************************************************************************************************************************************************/


IF x_id_user < 1 THEN
  SELECT id_person INTO x_id_user FROM xm.sc_access WHERE k_access = v_access_key LIMIT 1;
  x_id_user := COALESCE( x_id_user, 0);
END IF;


IF x_id_user < 1 THEN
  o_error := 60004; x_msg := 'Wrong access key'; x_note := 'WRONG';
  o_res   := xm.f_return_code(o_error, x_id_user, 0, x_msg, x_note);
RETURN; END IF;



----------------------------------------------------------------------------------------------------------------------------------


select id_status, f_login INTO x_id_status, x_user_login from xm.h_person where id_person = x_id_user;

x_id_status  := COALESCE(x_id_status, 0);
x_user_login := COALESCE(x_user_login, x_empty);


IF x_id_status = fn.status_locked() AND x_user_login != x_admin_login    THEN
  o_error := 60006; x_msg := 'The user account is locked'; x_note := 'LOCKED';
  o_res   := xm.f_return_code(o_error, x_id_user,0, x_msg, x_note);
RETURN; END IF;

IF x_id_status = fn.status_deleted() AND x_user_login != x_admin_login   THEN
  o_error := 60006; x_msg := 'The user account is deleted'; x_note := 'DELETED';
  o_res   := xm.f_return_code(o_error, x_id_user,0, x_msg, x_note);
RETURN; END IF;

IF x_id_status = fn.status_unknown() AND x_user_login != x_admin_login   THEN
  o_error := 60006; x_msg := 'The user account status is not active'; x_note := 'NOT_ACTIVE';
  o_res   := xm.f_return_code(o_error, x_id_user,0, x_msg, x_note);
RETURN; END IF;

----------------------------------------------------------------------------------------------------------------------------------

x_note := 'OK';

IF x_rc != 0 THEN
  ---- По идее в этот блок программа не должна попасть никак ----
  x_note := 'ERROR';
END IF;


o_error := x_rc;
o_res   := xm.f_return_code(o_error, x_id_user, 0,x_msg, x_note, x_json, x_pak, x_com);

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS  x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );

o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
(
    v_id_person => x_id_user,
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
    v_code_request => x_empty,

    v_request      => x_req,
    v_module       => x_proc,

    v_state        => x_state,
    v_exc          => x_exc,
    v_table        => x_table,
    v_id_event     => x_id_event
);

o_res := xm.f_return_code(o_error, x_id_user, x_id_event, x_msg, x_exc, x_req, x_pak, x_com);

END;
$$;
CREATE PROCEDURE xm.p_access_key_refresh(INOUT o_res text, INOUT o_error integer, IN v_info text, IN v_access_key_old text, IN v_refresh_key_old text, IN v_address_server text, IN v_address_client text, IN v_recursion integer)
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
 x_proc        TEXT     := 'xm.p_access_key_refresh'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_error                 TEXT :=  'Error'   ;
 x_success               TEXT :=  'Success' ;
 x_access_key_new        TEXT;
 x_refresh_key_new       TEXT;

 x_access_key_current    TEXT;
 x_refresh_key_current   TEXT;
 x_logout_key            TEXT;

 x_id_status             INTEGER;
 x_is_expired            INTEGER;
 x_key_length            INTEGER := xn.int4_sys_access_key_min_length();
  
 x_error_occurred        INTEGER := 0;
  
 i_lang                  INTEGER := 0; 
 x_lang                  TEXT    := 'eng';
  
 x_time_event            TIMESTAMP(3);

BEGIN
/* =================================================================================================================================================== */

o_error  := 0;

SELECT  k_access,             k_refresh,             k_logout,     id_event,    id_person, code_lang, id_lang, is_expired,   d_create
INTO    x_access_key_current, x_refresh_key_current, x_logout_key, x_id_event,  x_id_user, x_lang,    i_lang,  x_is_expired, x_time_event
FROM    xm.sc_access
WHERE   k_access = v_access_key_old OR k_refresh = v_refresh_key_old ---- TODO:  применить AND вместо OR (?) ----
ORDER BY id_event DESC LIMIT 1;

---- Обновить данные по истёкшему ключу  v_access_key_old или v_refresh_key_old можно только в течение 10 секунд после получения новых ключей ----
IF ( (x_is_expired != 0) AND (fn.date_diff('second', x_time_event, d_current) > 10) ) THEN
  x_id_user := 0;
  x_com     := x_error;
  x_note    := 'The key you provided has expired'; ---- at ' || to_char(x_time_event, 'YYYY-MM-DD HH24:MI:SS');
END IF;


v_access_key_old  := x_access_key_current;
v_refresh_key_old := x_refresh_key_current;

x_id_user = COALESCE(x_id_user, 0);

IF x_id_user <= 0 THEN ---- User not found ---- 
  x_msg := 'User not found';
  ---- x_msg := 'User not found; ' || ' id_person = ' || x_id_user::TEXT || 'access_key_old = ' || COALESCE(v_access_key_old,'NULL') || '; refresh key old = ' || COALESCE(v_refresh_key_old, 'NULL')  ;
  x_note  := x_error;
  o_error := 60004;
  o_res   := xm.f_return_code(o_error, 0,  0,x_msg, x_note, x_req, x_pak, x_com);
RETURN; END IF;

SELECT id_status INTO x_id_status FROM xm.h_person WHERE id_person > 0 AND id_person = x_id_user;

IF x_id_status != fn.status_active() THEN
  
  x_note := x_error;  
  x_msg   := 'User is not active';
  
  IF x_id_status = fn.status_locked()  THEN x_msg   := 'User is locked';   END IF;
  IF x_id_status = fn.status_deleted() THEN x_msg   := 'User is deleted';  END IF;
  
  o_error := 60006;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, x_req, x_pak, x_com);

RETURN; END IF;

-------------------------------------------------------------------------------------------------------------




IF EXISTS ---- Указанные пользователем ключи (которые он ошибочно принял за старые) являются не старыми, а совсем свежими - только что выданными ----
  (
    SELECT * from xm.sc_access
    WHERE
      k_access    = v_access_key_old  AND
      k_refresh   = v_refresh_key_old AND
      is_expired  = 0                 AND
      fn.date_diff('second', d_current, d_create) < 30
  )
THEN ---- Не разрешать получать новый ключ, если текущий ключ был выдан всего 30 секунд назад ----
  x_pak    := xm.f_two_keys_as_json (v_access_key_old, v_refresh_key_old);
  o_error  := 0;
  o_res    := xm.f_return_code(o_error, 0,  0,v_access_key_old, v_refresh_key_old, x_req, x_pak, x_com);
RETURN; END IF;







x_access_key_new  := fx.random_code(x_key_length);
x_refresh_key_new := fx.random_code(x_key_length);
x_error_occurred := 0;

/* >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> */
---- Если несколько запросов на обновление ключа выполняются одновременно - в данном случае только один их них сможет выполнить INSERT INTO ----
/* >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> */
BEGIN

  INSERT INTO xm.sc_refresh
  ( id_event,   k_new_access,   k_new_refresh,   k_old_access,   k_old_refresh    )
  VALUES
  ( x_id_event, x_access_key_new, x_refresh_key_new, v_access_key_old, v_refresh_key_old  );

  UPDATE xm.sc_access
  SET    is_expired = 1, d_refresh = d_current
  WHERE  k_access = v_access_key_old AND k_refresh = v_refresh_key_old AND is_expired = 0;

  INSERT INTO xm.sc_access
  ( id_person, is_expired, k_access, k_refresh, k_logout, code_lang, id_lang,  f_server, f_client   )
  VALUES
  ( x_id_user, 0,x_access_key_new,x_refresh_key_new,x_logout_key, x_lang, i_lang, v_address_server,v_address_client );

  DELETE FROM xm.sc_refresh WHERE fn.date_diff('day', d_current, d_event) > 100;

EXCEPTION WHEN OTHERS THEN
  x_error_occurred := 1;
END;
/* >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> */

IF x_error_occurred = 0 THEN ---- 1-й способ сработал ----
  x_pak    := xm.f_two_keys_as_json  (x_access_key_new, x_refresh_key_new); x_com := x_success;
  o_error  := 0;
  o_res    := xm.f_return_code(o_error, 444001, 0,x_access_key_new, x_refresh_key_new, x_req, x_pak, x_com);
RETURN; END IF;

---- Во время попытки вставки данных в таблицу, произошла ошибка. Возьмём небольшую паузу ----
PERFORM  PG_SLEEP(0.25);


SELECT ---- 2-й способ получения новой пары ключей ----
  k_new_access,      k_new_refresh
INTO
  x_access_key_new,  x_refresh_key_new
FROM
  xm.sc_refresh
WHERE
  k_old_access = v_access_key_old AND k_old_refresh = v_refresh_key_old;


x_access_key_new  := COALESCE(x_access_key_new,  x_empty);
x_refresh_key_new := COALESCE(x_refresh_key_new, x_empty);

IF ( ( LENGTH(x_access_key_new) >= x_key_length ) AND ( LENGTH(x_refresh_key_new) >= x_key_length) ) THEN
  x_pak    := xm.f_two_keys_as_json (x_access_key_new, x_refresh_key_new);  x_com := x_success;
  o_error  := 0;
  o_res    := xm.f_return_code(o_error, 444002, 0, x_access_key_new, x_refresh_key_new, x_req, x_pak, x_com);
RETURN; END IF;


---- 3-й способ получения новой пары ключей ----
SELECT k_new_access, k_new_refresh INTO x_access_key_new,  x_refresh_key_new
FROM xm.sc_refresh
WHERE id_event = ( select MAX(id_event) FROM xm.sc_access WHERE id_person = x_id_user AND id_event > x_id_event AND k_logout = x_logout_key );


IF ( ( LENGTH(x_access_key_new) >= x_key_length ) AND ( LENGTH(x_refresh_key_new) >= x_key_length) ) THEN
  x_pak    := xm.f_two_keys_as_json      (x_access_key_new, x_refresh_key_new); x_com := x_success;
  o_error  := 0;
  o_res    := xm.f_return_code(o_error, 444003, 0, x_access_key_new, x_refresh_key_new, x_req, x_pak, x_com);
RETURN; END IF;



---- Если все способы получения новой пары ключей не сработали то клиенту вернём сообщение об ошибке ----

x_pak    := xm.f_two_keys_as_json(v_access_key_old, v_refresh_key_old);  x_com := x_error;
o_error  := 60001;
o_res    := xm.f_return_code(o_error, 0, 0, v_access_key_old, v_refresh_key_old, x_req, x_pak, x_com);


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
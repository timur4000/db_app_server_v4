CREATE PROCEDURE xm.p_access_key_logout(INOUT o_res text, INOUT o_error integer, IN v_info text, IN v_access_key text, IN v_logout_key text, IN v_address_server text, IN v_address_client text)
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
 x_id_event    INT8 := 0;
 x_id_user     INTEGER := 0;

 x_proc        TEXT         := 'xm.p_access_key_logout'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;
 x_person_name TEXT; x_person_codes   TEXT; x_access_key TEXT; x_logout_key TEXT; z_res TEXT; z_error INT4; x_level INT4 := fn.log_level_info();

 vx_lang       TEXT;
 vi_lang       INTEGER;
 b_service     BOOLEAN;
 x_service     TEXT := 'Service account';

BEGIN
/* =================================================================================================================================================== */

---- Для удаления ключей достаточно предъявить только один из двух ключей - либо AccessKey либо LogoutKey

SELECT k_access, k_logout, id_person, id_event, id_lang INTO x_access_key, x_logout_key, x_id_user, x_id_event, vi_lang
FROM   xm.sc_access
WHERE
  f_server = v_address_server /* AND is_expired = 0 AND address_client = v_address_client */    AND
  (
    (k_access = v_access_key) OR (k_logout = v_logout_key AND LENGTH(v_logout_key) > 0)
  )
ORDER BY id_event DESC
LIMIT 1;

x_id_user := COALESCE( x_id_user, 0 );


IF x_id_user <= 0 THEN
  CALL xm.p_unauthorized_access( o_res => o_res, o_error => o_error, v_info => v_info, v_address_server => v_address_server, v_address_client => v_address_client );
  o_error := 60008;
  o_res   := xm.f_return_code(o_error, 0, 0, 'Unauthorized access', x_proc);
RETURN; END IF;


vx_lang = xm.f_get_code_lang(vi_lang, x_empty);

SELECT
  flag_sa,
  'login=' || f_login || '; ID=' || x_id_user::TEXT || '; personal code=' || f_code::TEXT || '; barcode=' || f_bar::TEXT || '; RFID code=' || f_rfid::TEXT || ';'
INTO b_service, x_person_codes FROM xm.h_person WHERE id_person = x_id_user;

IF b_service = FALSE THEN   x_service := x_empty;  END IF;


SELECT "PersonName" INTO x_com from xm.rs_one_person_name(x_id_user, vi_lang);

x_person_name  := fx.not_null(x_com);
x_person_codes := fx.not_null(x_person_codes);

DELETE FROM xm.sc_access  WHERE id_person    = x_id_user   AND  k_logout     = x_logout_key;
DELETE FROM xm.sc_refresh WHERE k_old_access = x_access_key OR  k_new_access = x_access_key;

o_error := 0;

IF EXISTS ( SELECT * FROM xm.sc_access WHERE id_person = x_id_user AND  ( ( k_access = v_access_key ) OR ( k_logout = v_logout_key ) ) ) THEN
  o_error  := 1;
  x_msg    := 'Failed to log out';
  x_level  := fn.log_level_error();
ELSE
  x_msg    := 'User has logged out';
END IF;


delete FROM xm.sc_access  WHERE fn.date_diff('day', d_create,  d_current) > 366;
delete FROM xm.sc_access  WHERE fn.date_diff('day', d_refresh, d_current) > 366;
delete FROM xm.sc_access  WHERE is_expired != 0 AND fn.date_diff('hour', d_create, d_current) > 24;
DELETE FROM xm.sc_refresh WHERE fn.date_diff('day', d_event, d_current) > 366;

x_note       := 'server=' || v_address_server || '; client=' || v_address_client;
x_logout_key := fx.start_and_end_of_string(x_logout_key, 4);

CALL xm.p_event
  (
    v_id_person    => x_id_user,
    v_id_lang      => vi_lang,
    v_id_msg       => 60040,

    v_id_log_level => x_level,
    v_id_entity    => 0,
    v_id_object    => 0,
    v_id_reg       => 0,

    v_code_entity  => x_empty,
    v_code_object  => x_person_codes,
    v_code_lang    => x_empty,
    v_name_object  => x_empty,
    v_desc_object  => x_service,
    v_prop_object  => x_logout_key,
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

x_note := x_person_name;
x_com  := x_person_codes;

CALL xm.p_event_log_delete_old_rows( o_res => z_res, o_error => z_error ) ;

o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_logout_key, x_pak, x_com);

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
CREATE PROCEDURE xm.p_password_select(INOUT o_res text, INOUT o_error integer, IN v_access_key text, IN v_login text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Выбрать пароль можно по логину пользователя или по ключу ACCESS_KEY ---- 

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_req         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event    BIGINT   := 0;
 x_id_user     INTEGER  := 0;
 x_id_status   INTEGER  := 0;

 x_proc        TEXT     := 'xm.p_password_select'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

BEGIN
/* =================================================================================================================================================== */

o_error := 0;
o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note);

v_login := lower(fx.not_null(v_login));

x_id_user := xm.f_get_id_user(0, v_access_key);


IF NOT EXISTS(select * from xm.h_person where id_person > 0 AND f_login = v_login AND LENGTH(v_login) > 0)
THEN
  ---- Находим либо логин по имеющемуся id user 
  SELECT f_login   INTO v_login   FROM xm.h_person WHERE  id_person > 0 AND id_person = x_id_user;
ELSE
  ---- либо id user по имеющемуся логину
  SELECT id_person INTO x_id_user FROM xm.h_person WHERE  id_person > 0 AND f_login   = v_login AND LENGTH(f_login) > 0;
END IF;


IF NOT EXISTS(select * from xm.h_person WHERE id_person = x_id_user AND id_person > 0) THEN
  o_error := 60005;
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note);
RETURN; END IF;


SELECT id_status,   f_pwd_hash, f_salt_hash
INTO   x_id_status, x_msg,      x_note
FROM   xm.h_person
WHERE  id_person > 0 AND id_person = x_id_user;


o_error := 0;
o_res   := xm.f_return_code(o_error, x_id_status, 0, x_msg, x_note);

/* =================================================================================================================================================== */
EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS  x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME;  x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') ); 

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

 o_res := xm.f_return_code(o_error, 0, x_id_event, x_msg, x_note, x_req, x_pak, x_com);
 
END;
$$;
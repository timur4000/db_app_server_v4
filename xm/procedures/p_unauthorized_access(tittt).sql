CREATE PROCEDURE xm.p_unauthorized_access(INOUT o_res text, INOUT o_error integer, IN v_info text, IN v_address_server text, IN v_address_client text)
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
 x_id_event    BIGINT;
 x_id_user     INTEGER  := 0;
 x_ban         INTEGER  := 0;
 x_proc        TEXT     := 'xm.p_unauthorized_access'; 
 x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

BEGIN
/* =================================================================================================================================================== */

o_error := 0;
o_res   := xm.f_return_code(o_error,0, 0,x_msg, x_proc);

v_address_server = TRIM(v_address_server);
v_address_client = TRIM(v_address_client);

IF v_address_server = '127.0.0.1' THEN RETURN; END IF;
IF v_address_server = 'localhost' THEN RETURN; END IF;
IF v_address_client = '127.0.0.1' THEN RETURN; END IF;

-- TODO: create table xm.sc_allowed_clients

/*
IF EXISTS
  (
    Select * From xm.sc_allowed_clients
    Where
      address_server = v_address_server
      And
      address_client = v_address_client
  )
THEN
  RETURN;
END IF;
*/

--------------------------------------------------------------------------------------------------------------------

IF EXISTS
  (
    SELECT * FROM xm.sc_attempt
    WHERE f_server = v_address_server And f_client = v_address_client And is_banned != 0
  )
THEN

  SELECT  ( ABS(ban_count) ) * xn.int4_sys_first_ban_duration_minutes() INTO x_ban
  FROM xm.sc_attempt
  WHERE f_server = v_address_server and f_client = v_address_client;

END IF;

--------------------------------------------------------------------------------------------------------------------

IF x_ban = 0 THEN

  IF EXISTS (SELECT * FROM xm.sc_attempt WHERE f_server = v_address_server And f_client = v_address_client) THEN

    UPDATE xm.sc_attempt
    SET failure_count = ABS(failure_count) + 1, d_last_attempt = CURRENT_TIMESTAMP
    WHERE f_server = v_address_server And f_client = v_address_client;


    IF EXISTS (SELECT * FROM xm.sc_attempt WHERE f_server = v_address_server And f_client = v_address_client And failure_count >= xn.int4_sys_unauthorized_access_attempts()) THEN
      ---- В этом блоке мы баним IP-адрес клиента ----

      ---- В переменной x_ban - количество минут, на которые нужно забанить клиента ----
      ---- Если при разбане не сбрасывать ban_count до нуля то каждый следующий бан будет на всё больший период ----

      SELECT    (ABS(ban_count) + 1) * xn.int4_sys_first_ban_duration_minutes() INTO x_ban
      FROM xm.sc_attempt
      WHERE f_server = v_address_server And f_client = v_address_client;

      UPDATE xm.sc_attempt
      SET ban_count = ABS(ban_count) + 1, is_banned = 1, failure_count = 0, d_remove_ban = CURRENT_TIMESTAMP::TIMESTAMP(0) + ABS(1.0 * x_ban / 1440.0)
      WHERE f_server = v_address_server And f_client = v_address_client;

      ---- Заодно удаляем ACCESS KEY клиента если он был ----
      ---- DELETE FROM xm.h_access  WHERE  address_server = v_address_server And address_client = v_address_client;

      x_msg  := 'Server=' || v_address_server;
      x_note := 'Client=' || v_address_client;

      CALL xm.p_event
          (
          v_id_person => x_id_user,
          v_id_lang   => 0,
          v_id_msg    => 60008,

          v_id_log_level => cn.log_level_warning(),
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
          v_note_event   => x_note,
          v_code_request => x_empty,

          v_request      => x_req,
          v_module       => x_proc,

          v_state        => x_state,
          v_exc          => x_exc,
          v_table        => x_table,
          v_id_event     => x_id_event
          );

    END IF;

  END IF;

ELSE

  INSERT INTO xm.sc_attempt
  ( f_server,   f_client,    failure_count,  ban_count, is_banned, d_remove_ban                                           )
  VALUES
  ( v_address_server, v_address_client,  1,              0,         0,         CURRENT_TIMESTAMP::TIMESTAMP(0) + INTERVAL '1 minute'  );

END IF;


o_error := 0;
o_res   := xm.f_return_code(o_error, x_ban, 0, x_msg, x_note, x_req, x_pak, x_com);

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
CREATE PROCEDURE wms.p_item_update_history(IN i_invoker integer, IN v_code_req text, IN v_client_req text, IN v_id_item bigint, IN v_throw_exception boolean, INOUT v_id_mov bigint)
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_msg	       TEXT := '';
  x_pak 		   TEXT := '';
  x_exc		     TEXT := '';
  x_com        TEXT := '';
  x_note		   TEXT := '';
  x_table	     TEXT := '';
  x_state      TEXT := '';
  x_empty      TEXT := '';

  o_error       INTEGER      := 0;
  x_id_event    BIGINT       := 0;
  x_proc        TEXT         := 'wms.p_item_update_history';  b_access  BOOLEAN  := FALSE;
  d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  x_record      wms.h_item%ROWTYPE;

BEGIN

/* =================================================================================================================================================== */

x_record := wms.qs_item_history_last_record(v_id_item); ---- Получаем последнюю имеющуюся запись из истории движений данноло предмета ----

IF (x_record IS NULL) OR (x_record.id_mov IS NULL) OR (x_record.id_item IS NULL) THEN

    UPDATE wms.w_item
    SET
      id_mov_last  = id_mov,
      flag_arrival = 0,
      flag_action  = 0,       ---- Если flag_action = 0  это означает поставить предмет на драфт (в данном случае в список на поступление) ----
      d_item       = d_create
    WHERE id_item  = v_id_item RETURNING id_mov_last INTO v_id_mov;

  ELSE

    UPDATE wms.w_item
    SET
      id_mov_last = x_record.id_mov,
      flag_action = x_record.flag_action,
      d_item      = x_record.d_mov
    WHERE id_item = v_id_item RETURNING id_mov_last INTO v_id_mov;

END IF;

v_id_mov := COALESCE(v_id_mov, 0);

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME;
x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );

IF v_throw_exception THEN

  call xm.p_throw_exception
      (
      v_msg    := x_msg,
      v_detail := x_exc,
      v_hint   := x_e1,
      v_schema := x_t1,
      v_table  := x_table,
      v_column := x_t3
      );

END IF;


o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
    v_id_person    => i_invoker,
    v_id_lang      => 0,
    v_id_msg       => o_error,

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
    v_code_request => v_code_req,

    v_request      => v_client_req,
    v_module       => x_proc,

    v_state        => x_state,
    v_exc          => x_exc,
    v_table        => x_table,
    v_id_event     => x_id_event
  );

END;
$$;
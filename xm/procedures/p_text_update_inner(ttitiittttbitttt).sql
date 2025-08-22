CREATE PROCEDURE xm.p_text_update_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_row bigint, IN vi_status integer, IN vx_column text, IN vx_note text, IN vx_desc text, IN vx_value text)
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_msg	         TEXT := '';
  x_exc		       TEXT := '';
  x_pak          TEXT := '';
  x_com          TEXT := '';
  x_note		     TEXT := '';
  x_table	       TEXT := '';
  x_state        TEXT := '';
  x_empty        TEXT := '';
  x_id_event     BIGINT   := 0;
  x_proc         TEXT     := 'xm.p_text_update_inner';
  d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  z_count        BIGINT; b_access BOOLEAN;   z_id_status_new  INTEGER; zi_entity INTEGER; zi_object BIGINT;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_auditor(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);

IF b_access = false THEN
  o_error := 60009; x_msg := 'You have no permission to change text property of the object';
  o_res := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF (NOT EXISTS(SELECT * FROM xm.t_text_prop WHERE id_prop = vi_row)) OR (vi_row <= 0) THEN
  o_error := 60019; x_msg  := 'Text property is not found';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; end if;



SELECT id_entity, id_object INTO zi_entity, zi_object FROM xm.t_text_prop WHERE id_prop = vi_row;



---- Если задано имя столбца то процедура обновит только 1 ячейку ----
IF vx_column = 'IdStatus' THEN
  UPDATE xm.t_text_prop SET id_status = vi_status WHERE id_prop = vi_row RETURNING id_status INTO z_id_status_new;
END IF;



INSERT INTO xm.t_text_prop_txt (id_prop, id_lang, f_value, f_note, f_desc) 
VALUES (vi_row, i_lang, vx_value, vx_note, vx_desc) ON CONFLICT DO NOTHING;

IF vx_column = 'TextNote' THEN
  UPDATE xm.t_text_prop_txt SET f_note = vx_note WHERE id_lang = i_lang AND id_prop = vi_row;
END IF;

IF vx_column = 'TextDesc' THEN
  UPDATE xm.t_text_prop_txt SET f_desc = vx_desc WHERE id_lang = i_lang AND  id_prop = vi_row;
END IF;

IF vx_column = 'TextValue' THEN
  UPDATE xm.t_text_prop_txt SET f_value = vx_value WHERE id_lang = i_lang AND  id_prop = vi_row;
END IF;


---- Если не задано имя столбца то процедура обновит все ячейки данной строки ----
IF vx_column = x_empty THEN

  UPDATE xm.t_text_prop_txt
  SET    f_note  = vx_note, f_desc = vx_desc, f_value = vx_value
  WHERE  id_lang = i_lang AND id_prop = vi_row;

  UPDATE xm.t_text_prop SET id_status = vi_status WHERE id_prop = vi_row RETURNING id_status INTO z_id_status_new;

END IF;


call xm.p_text_select_inner
(
    o_list    := o_list,
    o_res     := o_res,
    o_error   := o_error,
    v_info    := v_info,
    i_invoker := i_invoker,
    i_lang    := i_lang,
    v_lang    := v_lang,
    v_key     := v_key,
    v_req     := v_req,
    v_code    := v_code,

    vi_row    := 0,
    vi_reg    := 0,

    vi_object := zi_object,
    vi_entity := zi_entity,
    vx_entity := x_empty
);

o_error := 0;

o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);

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
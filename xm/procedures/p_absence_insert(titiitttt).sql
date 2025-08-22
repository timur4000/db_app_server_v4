CREATE PROCEDURE xm.p_absence_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Добавление записи об отсутствии персоны на рабочем месте ----

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'xm.p_absence_insert'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_update        BOOLEAN  := false; b_access BOOLEAN := false; z_id_reg BIGINT; 
 z_id_row        BIGINT   := 0;
 z_id_person     INTEGER  := 0;

 z_start         TIMESTAMP(0);
 z_end           TIMESTAMP(0);
 z_id_absence    INTEGER;
 z_note_absence  TEXT;

 v_code_entity   TEXT := cx.entity_hr_absence();  ---- ! ! ! ! ! ! ! ----

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_person    := xm.f_json_get_id_person  (v_req );
z_start        := xm.f_json_timestamp      ('DateStart',   d_current,    v_req);
z_end          := xm.f_json_timestamp      ('DateEnd',     d_current,    v_req);
z_id_absence   := xm.f_json_nn_int4        ('IdAbsence',   v_req);
z_note_absence := xm.f_json_text           ('NoteAbsence', v_req);

z_id_row       := xm.f_json_nn_int8        ('IdRow', v_req);

b_access :=
    ro.is_hr_chief(i_invoker)         OR
    ro.is_sec_admin(i_invoker)        OR
    ro.is_hr_officer(i_invoker)       OR
    ro.is_admin_or_deputy (i_invoker) OR ro.is_hr_manager(i_invoker, z_id_person);

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to add a person absence';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;



IF NOT EXISTS(select * from xm.h_person where id_person > 0 and id_person = z_id_person and id_status != cn.status_deleted()) THEN
  o_error  := 60041;
  x_msg    := 'Could not find the person you specified';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF EXISTS(select * from xm.h_person where id_person > 0 and id_person = z_id_person and flag_sa) THEN
  o_error  := 60041;
  x_msg    := 'Adding an absence record is not allowed for service accounts';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF (z_start >= z_end) THEN
  o_error  := 60041;
  x_msg    := 'The start date of the interval must be before the end date';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF ( z_start + INTERVAL '30 minutes' > z_end ) THEN
  o_error  := 60041;
  x_msg    := 'The time interval is too short';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF ( z_id_absence <= 0 ) THEN
  o_error  := 60041;
  x_msg    := 'You did not specify the reason for absence';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;






---- Обратите внимание на то, что в условии написано  id_absence = z_id_absence (то есть удалим строку если причина отсутствия персоны та же самая) ----
IF EXISTS ( SELECT * FROM xm.h_absence WHERE id_person = z_id_person AND id_absence = z_id_absence AND fb.time_intersection(d_start, d_end, z_start, z_end) ) THEN
  DELETE FROM xm.h_absence WHERE id_person = z_id_person AND id_absence = z_id_absence AND fb.time_intersection(d_start, d_end, z_start, z_end);
  z_update := TRUE;
END IF;

IF z_id_row > 0 AND EXISTS ( SELECT * FROM xm.h_absence WHERE id_row = z_id_row ) THEN
  DELETE FROM xm.h_absence WHERE id_row = z_id_row;
  z_update := TRUE;
END IF;

IF EXISTS ( SELECT * FROM xm.h_absence WHERE id_person = z_id_person AND d_start <= z_start AND d_end >= z_end) THEN
  DELETE FROM xm.h_absence WHERE id_person = z_id_person AND d_start <= z_start AND d_end >= z_end;
  z_update := TRUE;
END IF;

IF EXISTS ( SELECT * FROM xm.h_absence WHERE id_person = z_id_person AND z_start <= d_start AND z_end >= d_end) THEN
  DELETE FROM xm.h_absence WHERE id_person = z_id_person AND z_start <= d_start AND z_end >= d_end;
  z_update := TRUE;
END IF;






z_id_reg := xm.f_create_new_id_reg (0, v_code_entity );

INSERT INTO xm.h_absence
  ( id_person,   id_invoker, id_absence, id_reg,  d_start, d_end )
VALUES
  (z_id_person, i_invoker, z_id_absence, z_id_reg, z_start, z_end )
RETURNING id_row INTO z_id_row;

INSERT INTO xm.h_absence_txt (id_row, id_lang, f_note) VALUES (z_id_row, i_lang, z_note_absence);

---- z_note_absence := xm.f_auto_add_text(i_lang, v_lang, z_note_absence);

b_access := xm.f_register_id_object_after_creating(z_id_reg, 0, v_code_entity, z_id_row, true);


call xm.p_absence_select_inner
(
    o_list     := x_pak,
    o_res      := o_res,
    o_error    := o_error,
    v_info     := v_info,
    i_invoker  := i_invoker,
    i_lang     := i_lang,
    v_lang     := v_lang,
    v_key      := v_key,
    v_req      := v_req,
    v_code     := v_code,

    vi_person  := z_id_person,
    vi_row     := 0,
    vb_asc     := true
);


x_note := CASE WHEN z_update THEN 'The record has been updated' ELSE '' END;

o_error := 0;

o_res   := xm.f_return_code(o_error, z_id_person, 0, x_msg, x_note, v_req, x_empty, x_com);

o_res   := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, 'Absence');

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
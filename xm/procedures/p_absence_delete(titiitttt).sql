CREATE PROCEDURE xm.p_absence_delete(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_absence_delete'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 
 
 vi_reg BIGINT; vi_entity INTEGER; vx_entity TEXT := cx.entity_hr_absence();  vi_person INTEGER; z_id_row BIGINT; vx_person_name TEXT;
  
BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

vi_entity := xm.f_get_id_entity(vx_entity, true);

z_id_row  := xm.f_json_nn_int8 ('IdRow',  0,  v_req);

SELECT id_person INTO vi_person FROM xm.h_absence where id_row = z_id_row; 
vi_person := fn.not_null(vi_person);

b_access :=
    ro.is_hr_chief(i_invoker)              OR
    ro.is_sec_admin(i_invoker)             OR
    ro.is_hr_registrar(i_invoker)          OR
    ro.is_deputy (i_invoker)               OR 
    ro.is_hr_manager(i_invoker, vi_person);

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to delete a record about person absence';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF NOT EXISTS(select * from xm.h_absence where id_row = z_id_row) THEN
  o_error  := 60041;
  x_msg    := 'Could not find the record you specified';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


--------------------------------------------------------------------------------------------------------------------------------------------
---- Собираем сведения о записи, которую собираемся удалить. Эти данные должен получить клиент после удаления записи ---- 
--------------------------------------------------------------------------------------------------------------------------------------------
SELECT
  fx.date_to_string_minutes(a1.d_start) || ' - ' || fx.date_to_string_minutes(a1.d_end) || ' ' || a2.f_name
INTO 
  x_note ---- Период и название причины отсутствия ----
FROM xm.h_absence a1 INNER JOIN xc.rs_absence_v1(i_lang) a2 ON a1.id_absence = a2.id_object
WHERE id_row = z_id_row;

x_note := fx.not_null(x_note);

SELECT f_note INTO x_com FROM xm.h_absence_txt WHERE id_lang = i_lang AND id_row = z_id_row; ---- Примечание ----

x_com := fx.not_null(x_com);

---- Имя персоны и её идентификатор ----
SELECT "PersonName" || ' (ID = ' || "IdPerson"::TEXT || ')' INTO vx_person_name FROM xm.rs_one_person_name(vi_person, i_lang);

x_note := x_note || chr(13) || chr(10) || fx.not_null(vx_person_name);
--------------------------------------------------------------------------------------------------------------------------------------------



DELETE FROM xm.h_absence WHERE id_row = z_id_row RETURNING id_reg INTO vi_reg;

b_access := xm.f_register_id_object_after_deleting(vi_reg, vi_entity, vx_entity, z_id_row, TRUE);


x_msg    := 'A record has been deleted';
o_res    := xm.f_return_code(o_error, z_id_row, 0, x_msg, x_note, v_req, x_empty, x_com);

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );
 x_note  := x_e1;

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
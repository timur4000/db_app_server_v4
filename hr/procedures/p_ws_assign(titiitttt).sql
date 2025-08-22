CREATE PROCEDURE hr.p_ws_assign(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'hr.p_ws_assign'; b_access BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_object       INTEGER    := 0;  ---- Идентификатор объекта "Рабочая смена"
 z_delete          INTEGER    := 0;  ---- Если равно 1 или больше - значит удаление смены
 z_id_person       INTEGER    := 0;  ---- Персона, для которой выполняется действие (может быть равна нулю)
 z_id_cat          INTEGER    := 0;  ---- Категория сотрудника. Если больше нуля, то для всех персон данной категории выполняется действие.
 z_id_pos          INTEGER    := 0;  ---- Должность сотрудника. Если больше нуля, то для всех персон данной должности выполняется действие.
 z_id_unit         INTEGER    := 0;  ---- Подразделение сотрудника. Если больше нуля, то для всех персон данного отдела выполняется действие.

 b_delete          BOOLEAN; 
  
BEGIN
  
/* =================================================================================================================================================================================================================================================== */

z_id_object   := xm.f_json_int4   ('IdWorkShift',    v_req);   ---- При выполнении удаления данная переменная должна содержать значение равное нулю ----
z_delete      := xm.f_json_int4   ('Delete',         v_req);

z_id_person   := xm.f_json_int4   ('IdUser',         v_req);
z_id_cat      := xm.f_json_int4   ('IdCategory',     v_req);
z_id_pos      := xm.f_json_int4   ('IdPosition',     v_req);
z_id_unit     := xm.f_json_int4   ('IdUnit',         v_req);

b_delete      := fb.convert_integer_to_boolean(z_delete);

call hr.p_ws_assign_inner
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
  
    vi_work_shift := z_id_object,
    vi_person     := z_id_person,
    vi_hr_cat     := z_id_cat,
    vi_unit       := z_id_unit,
    vi_position   := z_id_pos,
    vb_delete     := b_delete
);

o_res   := xm.f_return_code_add(o_res, x_pak, 1,1, o_error, 'Assign work shift to persons');


/* =================================================================================================================================================================================================================================================== */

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
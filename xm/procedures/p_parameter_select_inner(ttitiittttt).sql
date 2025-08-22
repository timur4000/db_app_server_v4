CREATE PROCEDURE xm.p_parameter_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vx_parameter text)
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
  x_id_event     BIGINT   := 0; b_access BOOLEAN := FALSE;
  x_proc         TEXT         := 'xm.p_parameter_select_inner';
  d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_auditor(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);

IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to view the parameter list';
  o_res := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

o_list := json_agg(query1) FROM
(
SELECT

p.id_parameter      as "IdParameter",
p.f_main_group      as "GroupParameter",
p.f_sub_group       as "SubGroup",
p.id_type_parameter as "IdTypeParameter",
p.is_editable       as "IsEditable",
p.is_active         as "IsActive",
p.is_hidden         as "IsHidden",
p.f_note            as "NoteParameter",
p.value_integer     as "ValueInteger",
p.value_string      as "ValueString",
p.value_min         as "ValueMin",
p.value_max         as "ValueMax",
t.n_type_parameter  as "NameTypeParameter",
p.f_rank            as "RankObject",
p.f_tag             as "TagObject",
p.f_func            as "FuncObject",

CASE t.id_type_parameter ---- 1 = INTEGER ; 2 = TEXT ; 3 = BOOLEAN ; ----
    WHEN 1 THEN CAST(p.value_integer as TEXT)
    WHEN 2 THEN p.value_string
    WHEN 3 THEN CASE WHEN p.value_integer = 0 THEN 'NO'::TEXT ELSE 'YES'::TEXT END
    WHEN 0 THEN x_empty
END as "ValueDisplay",

CASE t.id_type_parameter 
    WHEN 3 THEN
    CASE WHEN p.value_integer = 0 THEN '0'::TEXT ELSE '1'::TEXT END
    ELSE x_empty
END as "ValueBoolean" ---- Этот столбец нужен только для раскрашивания строк грида и только по строкам boolean ----
      
FROM

xm.a_parameter p  INNER JOIN xm.a_type_parameter t  on p.id_type_parameter = t.id_type_parameter
    
WHERE (id_parameter = vx_parameter OR vx_parameter = x_empty) AND is_hidden = 0   

ORDER BY p.f_main_group, p.f_sub_group, p.f_rank, p.id_parameter

) query1;

o_list := fx.check_collection_is_not_null(o_list);

o_res := xm.f_return_code(o_error, 0,  0, x_msg, x_note, v_req);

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
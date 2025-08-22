CREATE PROCEDURE xm.p_parameter_update_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vx_parameter text, IN vx_value text, IN vi_value bigint)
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
  x_id_event     BIGINT   := 0; b_access BOOLEAN;

  x_proc         TEXT         := 'xm.p_parameter_update_inner';
  d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;
  x_id_type      INTEGER; x_editable INTEGER; x_hidden INTEGER; x_group TEXT;

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

call xm.p_parameter_select_inner
(
o_list       := o_list,
o_res        := o_res,
o_error      := o_error,
v_info       := v_info,
i_invoker    := i_invoker,
i_lang       := i_lang,
v_lang       := v_lang,
v_key        := v_key,
v_req        := v_req,
v_code       := v_code,
vx_parameter := vx_parameter
);



IF ro.is_admin_or_chief(i_invoker)=FALSE THEN
  o_error := 60009; x_msg := 'You have no permission to change a value of the parameter of the information system';
  o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req);
RETURN; END IF;




SELECT
  id_type_parameter, is_editable,     is_hidden, f_main_group
INTO
  x_id_type,         x_editable,      x_hidden,  x_group
FROM
  xm.a_parameter
WHERE
  id_parameter = vx_parameter;



x_id_type := COALESCE(x_id_type, 0);

IF x_id_type <= 0 THEN
  o_error := 60001;  x_msg := 'Parameter is not found';
  o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req);
return; end if;

IF x_editable <= 0 THEN
  o_error := 60001;  x_msg := 'The parameter is read-only';
  o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req);
return; end if;

if (x_id_type = xn.get_id_type_boolean() ) then
  if (vi_value != 0) then
    vi_value := 1;
  end if;
end if;

if ( x_id_type = xn.get_id_type_integer() and exists(select * from xm.a_parameter where id_parameter = vx_parameter and value_max < vi_value) ) then
  select value_max into vi_value from xm.a_parameter where id_parameter = vx_parameter and value_max < vi_value;
end if;

if ( x_id_type = xn.get_id_type_integer() and exists(select * from xm.a_parameter where id_parameter = vx_parameter and value_min > vi_value) ) then
  select value_min into vi_value from xm.a_parameter where id_parameter = vx_parameter and value_min > vi_value;
end if;


-----------------------------------------------------------------------------------------------------------------------------
if ( x_id_type = xn.get_id_type_integer() ) then
  update xm.a_parameter set value_integer = vi_value where id_parameter = vx_parameter;
end if;
-----------------------------------------------------------------------------------------------------------------------------
if ( x_id_type = xn.get_id_type_boolean() ) then
  update xm.a_parameter set value_integer = vi_value where id_parameter = vx_parameter;
end if;
-----------------------------------------------------------------------------------------------------------------------------
if ( x_id_type = xn.get_id_type_string() ) then
  update xm.a_parameter set value_string  = vx_value where id_parameter = vx_parameter;
end if;
-----------------------------------------------------------------------------------------------------------------------------


call xm.p_parameter_select_inner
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
vx_parameter := vx_parameter
);

o_res  := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);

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
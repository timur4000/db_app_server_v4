CREATE PROCEDURE xm.p_event_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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

 x_id_event    BIGINT   := 0;
 x_id_user     INTEGER  := xm.f_get_id_user(i_invoker, v_key);

 x_proc        TEXT     := 'xm.p_event_select'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 b_desc          BOOLEAN  := false;
 b_count         BOOLEAN  := false;
 z_count         INTEGER  := 0;
 z_offset        INTEGER  := 0;
 z_limit         INTEGER  := 100000;

 vi_person       INTEGER := xm.f_get_id_person_from_json(v_req);
 vd_start        TIMESTAMP(0);
 vd_end          TIMESTAMP(0);

 vi_object       BIGINT;
 vi_log          INTEGER := xm.f_json_int4('IdLogLevel',   v_req);
 vi_entity       INTEGER := xm.f_json_int4('IdEntity',     v_req);
 vi_desc         INTEGER := xm.f_json_int4('Descending',   v_req);

 vx_note         TEXT := xm.f_json_text('TextNote',     v_req);
 vx_event        TEXT := xm.f_json_text('TextEvent',    v_req);
 vx_request      TEXT := xm.f_json_text('TextRequest',  v_req);
 vx_module       TEXT := xm.f_json_text('TextModule',   v_req);

 vx_state        TEXT := xm.f_json_text('TextState',    v_req);
 vx_exc          TEXT := xm.f_json_text('TextExc',      v_req);
 vx_login        TEXT := xm.f_json_text('UserLogin',    v_req);
 vx_person       TEXT := xm.f_json_text('NamePerson',   v_req);
 vx_code_entity  TEXT := xm.f_json_text('CodeEntity',   v_req);
 vx_code_object  TEXT := xm.f_json_text('CodeObject',   v_req);
 vx_code_request TEXT := xm.f_json_text('CodeRequest',  v_req);

 vx_log          TEXT := xm.f_json_text('CodeLogLevel', v_req);
 vx_name_object  TEXT := xm.f_json_text('NameObject',   v_req);
 vx_description  TEXT := xm.f_json_text('Description',  v_req);
 vx_prop         TEXT := xm.f_json_text('Properties',   v_req);
  
 vb_my_account   BOOLEAN := xm.f_json_int_as_boolean('MyAccountOnly', 0, v_req);

BEGIN
  
/* =================================================================================================================================================== */

i_lang  := xm.f_get_id_lang (i_lang, v_lang);


call xm.p_get_limit_and_offset( v_req => v_req, v_limit_default => 100000, o_limit => z_limit, o_offset => z_offset, o_count_only => z_count);

b_count  := fb.convert_integer_to_boolean(z_count, false);
b_desc   := fb.convert_integer_to_boolean(vi_desc, false);

vd_start := xm.f_json_timestamp('DateStart', d_current, v_req);
vd_end   := xm.f_json_timestamp('DateEnd',   d_current, v_req);

call xm.p_event_select_inner
(
    o_list    := x_pak,
    o_res     := o_res,
    o_error   := o_error,
    v_info    := v_info,
    i_invoker := i_invoker,
    i_lang    := i_lang,
    v_lang    := v_lang,
    v_key     := v_key,
    v_req     := v_req,
    v_code    := v_code,
  
    vi_person       := vi_person,
    vd_start        := vd_start,
    vd_end          := vd_end,
  
    vb_my_account   := vb_my_account,  
  
    vi_log          := vi_log,
    vi_entity       := vi_entity,
    vi_object       := vi_object,

    vx_note         := vx_note,
    vx_event        := vx_event,
    vx_request      := vx_request,
    vx_module       := vx_module,
    vx_state        := vx_state,
    vx_exc          := vx_exc,
    vx_login        := vx_login,
    vx_person       := vx_person,
    vx_code_entity  := vx_code_entity,
    vx_code_object  := vx_code_object,
    vx_code_request := vx_code_request,
    vx_log          := vx_log,
    vx_name_object  := vx_name_object,
    vx_description  := vx_description,
    vx_prop         := vx_prop,
  
    vi_limit        := z_limit,
    vi_offset       := z_offset,
    vb_count_only   := b_count,
    vb_descending   := b_desc
);

o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, 'Event');

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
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
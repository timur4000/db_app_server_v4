CREATE PROCEDURE xm.p_user_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_user_select'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_status     INTEGER  := 0;

 z_id_user       INTEGER  := 0;
 z_id_person     INTEGER  := 0;

 z_id_gen        INTEGER  := 0;
 z_id_cat        INTEGER  := 0;
 z_id_pos        INTEGER  := 0;
 z_id_unit       INTEGER  := 0;
 z_id_role       INTEGER  := 0; 
 z_age_min       INTEGER  := 0;
 z_age_max       INTEGER  := 0;
 z_has_login     INTEGER  := 0;

 z_service_acc   INTEGER  := 0;
 z_person_acc    INTEGER  := 0;

 z_count         INTEGER  := 0;
 z_offset        INTEGER  := 0;
 z_limit         INTEGER  := 100000;

 z_person_sn     TEXT;
 z_person_fn     TEXT;
 z_type          TEXT;

 z_person_rfid    TEXT;
 z_person_code    TEXT;
 z_person_barcode TEXT;
 z_user_login     TEXT;

 z_permission     BOOLEAN  := false;
  
BEGIN
/* =================================================================================================================================================== */

z_id_person    := xm.f_get_id_person_from_json(v_req);
z_id_user      := z_id_person;

z_id_status    := xm.f_json_nn_int4    ('IdStatus',      v_req);
z_has_login    := xm.f_json_nn_int4    ('HasLogin',      v_req);

z_person_acc   := xm.f_json_nn_int4    ('PersonAccounts',    v_req); ---- Если = 1 то выводить  строки соответствующие людям ----
z_service_acc  := xm.f_json_nn_int4    ('ServiceAccounts',   v_req); ---- Если = 1 то выводить  строки соответствующие служебным учётным записям ----

z_id_unit        := xm.f_json_nn_int4  ('IdUnit',       v_req);
z_id_gen         := xm.f_json_nn_int4  ('IdGender',     v_req);
z_id_cat         := xm.f_json_nn_int4  ('IdCategory',   v_req);
z_id_pos         := xm.f_json_nn_int4  ('IdPosition',   v_req);

z_id_role        := xm.f_json_nn_int4  ('IdRole',       v_req);

z_age_min         := xm.f_json_nn_int4 ('AgeMin',        v_req);
z_age_max         := xm.f_json_nn_int4 ('AgeMax',        v_req);

z_person_sn       := xm.f_json_text    ('SurName',       v_req);
z_person_fn       := xm.f_json_text    ('FirstName',     v_req);
z_type            := xm.f_json_text    ('TypeRequest',   v_req);

z_user_login      := xm.f_json_text    ('UserLogin',     v_req);
z_person_code     := xm.f_json_text    ('PersonCode',    v_req);
z_person_rfid     := xm.f_json_text    ('PersonRfid',    v_req);
z_person_barcode  := xm.f_json_text    ('PersonBarcode', v_req);

call xm.p_get_limit_and_offset( v_req => v_req, v_limit_default => 100000, o_limit => z_limit, o_offset => z_offset, o_count_only => z_count);
 
call xm.p_user_select_inner
(
    o_list    => x_pak,
    o_res     => o_res,
    o_error   => o_error,
    v_info    => v_info,
    i_invoker => i_invoker,
    i_lang    => i_lang,
    v_lang    => v_lang,
    v_key     => v_key,
    v_req     => v_req,
    v_code    => v_code,
    vi_person => z_id_person,
    vi_status => z_id_status,
    vi_gen    => z_id_gen,
    vi_cat    => z_id_cat,
    vi_pos    => z_id_pos,
    vi_unit   => z_id_unit,
    vi_role   => z_id_role,
  
    vi_age_min       => z_age_min,
    vi_age_max       => z_age_max,
    vi_has_login     => z_has_login,

    vi_person_acc    => z_person_acc,
    vi_service_acc   => z_service_acc,

    vi_count         => z_count,
    vi_offset        => z_offset,
    vi_limit         => z_limit,
    vx_login         => z_user_login,
    vx_person_sn     => z_person_sn,
    vx_person_fn     => z_person_fn,
    vx_person_code   => z_person_code,
    vx_person_bar    => z_person_barcode,
    vx_person_rfid   => z_person_rfid
);

o_res := xm.f_add_collection_if_no_error(o_error, o_res, x_pak, 1, 1, 'List of persons', 'Person', 'List of persons');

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
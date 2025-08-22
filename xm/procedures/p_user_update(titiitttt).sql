CREATE PROCEDURE xm.p_user_update(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_id_event    BIGINT := 0;

  x_proc        TEXT     := 'xm.p_user_update'; 
  d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  zd_birth    DATE;
  zi_person   INTEGER; 
  zi_unit     INTEGER;
  zi_gen      INTEGER;
  zi_status   INTEGER;
  zi_country  INTEGER;
  zi_pos      INTEGER;
  zi_cat      INTEGER;
  zi_nat      INTEGER;
  zi_resp     INTEGER;
  zi_empty    INTEGER;
  zi_reg      BIGINT;
    
  zx_person_sn   TEXT;
  zx_person_fn   TEXT;
  zx_person_pn   TEXT;
  zx_column_name TEXT;
    
  zx_salt  TEXT;
  zx_login TEXT;
  zx_pwd   TEXT;
  zx_note  TEXT;
  zx_code  TEXT;
  zx_rfid  TEXT;
  zx_bar   TEXT;
    
  zx_passport TEXT;
  zx_tag      TEXT;
  zx_service  TEXT;

BEGIN
/* =================================================================================================================================================== */

zx_column_name     := xm.f_json_text    ('ColumnName', 'unknown', v_req);
zi_person          := xm.f_get_id_person_from_json (v_req);

zi_resp        := xm.f_json_nn_int4 ('IdResp',            v_req);
zi_status      := xm.f_json_nn_int4 ('IdStatus',          v_req);
zi_gen         := xm.f_json_nn_int4 ('IdGender',          v_req);
zi_cat         := xm.f_json_nn_int4 ('IdCategory',        v_req);
zi_pos         := xm.f_json_nn_int4 ('IdPosition',        v_req);
zi_nat         := xm.f_json_nn_int4 ('IdNationality',     v_req);
zi_empty       := xm.f_json_nn_int4 ('ChangeEmptyOnly',   v_req);

zi_reg         := xm.f_json_nn_int8 ('IdReg',          v_req);
zi_unit        := xm.f_json_nn_int4 ('IdUnit',         v_req);
zi_country     := xm.f_json_nn_int4 ('IdCountry',      v_req);

zx_person_sn   := xm.f_json_text ('SurName',         v_req);
zx_person_fn   := xm.f_json_text ('FirstName',       v_req);
zx_person_pn   := xm.f_json_text ('Patronymic',      v_req);
zx_note        := xm.f_json_text ('UserNote',        v_req);

zx_login       := xm.f_json_text ('UserLogin',       v_req);
zx_pwd         := xm.f_json_text ('PasswordHash',    v_req);
zx_salt        := xm.f_json_text ('SaltHash',        v_req);

zx_code        := xm.f_json_text ('UserCode',       v_req );
zx_rfid        := xm.f_json_text ('UserRfid',       v_req );
zx_bar         := xm.f_json_text ('UserBarcode',    v_req );
zx_passport    := xm.f_json_text ('UserPassport',   v_req );
zx_tag         := xm.f_json_text ('UserTag',        v_req );
zx_service     := xm.f_json_text ('UserService',    v_req );

zd_birth       := xm.f_json_date('DateBirth', '19010101'::DATE, v_req);

call xm.p_user_update_one_cell_inner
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

vi_person := zi_person,
vi_reg    := zi_reg,

vx_column_name := zx_column_name,

vd_birth   := zd_birth,
vi_unit    := zi_unit,
vi_gen     := zi_gen,
vi_status  := zi_status,
vi_country := zi_country,

vi_pos     := zi_pos,
vi_cat     := zi_cat,
vi_nat     := zi_nat,
vi_resp    := zi_resp,
vi_empty   := zi_empty,

vx_person_sn := zx_person_sn,
vx_person_fn := zx_person_fn,
vx_person_pn := zx_person_pn,

vx_salt  := zx_salt,
vx_login := zx_login,
vx_pwd   := zx_pwd,
vx_note  := zx_note,
vx_code  := zx_code,
vx_rfid  := zx_rfid,
vx_bar   := zx_bar,

vx_passport := zx_passport,
vx_tag      := zx_tag,
vx_service  := zx_service
);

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
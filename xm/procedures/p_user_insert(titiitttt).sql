CREATE PROCEDURE xm.p_user_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_user_insert'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_d_birth         DATE;
 x_id_reg          BIGINT;

 x_id_unit         INTEGER;
 x_id_gender       INTEGER;
 x_id_status       INTEGER;
 x_id_country      INTEGER;
 x_id_position     INTEGER;
 x_id_category     INTEGER;
 x_id_nation       INTEGER;
 x_id_resp         INTEGER;
 x_is_service      INTEGER;
 x_id_person       INTEGER; 

 x_person_sn       TEXT;
 x_person_fn       TEXT;
 x_person_pn       TEXT;

 x_salt            TEXT;
 x_login           TEXT;
 x_password        TEXT;

 x_person_note     TEXT;
 x_person_code     TEXT;
 x_person_rfid     TEXT;
 x_person_barcode  TEXT;
 x_person_passport TEXT;

 x_tag     TEXT;
 x_service TEXT;
  
BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_d_birth          := xm.f_json_date('DateBirth', CAST('19010101' as DATE), v_req);

x_id_person        := xm.f_json_nn_int4('IdPerson',     v_req  );
x_id_reg           := xm.f_json_nn_int8('IdReg',        v_req  );

x_id_unit          := xm.f_json_nn_int4('IdUnit',        v_req );
x_id_gender        := xm.f_json_nn_int4('IdGender',      v_req );
x_id_status        := xm.f_json_nn_int4('IdStatus',      v_req );
x_id_country       := xm.f_json_nn_int4('IdCountry',     v_req );
x_id_position      := xm.f_json_nn_int4('IdPosition',    v_req );
x_id_category      := xm.f_json_nn_int4('IdCategory',    v_req );
x_id_nation        := xm.f_json_nn_int4('IdNationality', v_req );

x_id_resp          := xm.f_json_nn_int4('IdResp',        v_req ); ---- Кто является ответственным за данный аккаунт ----
x_is_service       := xm.f_json_nn_int4('FlagSa',        v_req ); ---- Является ли данный аккаунт служебным ----

x_person_sn        := xm.f_json_text('SurName',          v_req );
x_person_fn        := xm.f_json_text('FirstName',        v_req );
x_person_pn        := xm.f_json_text('Patronymic',       v_req );

x_salt             := xm.f_json_text('SaltHash',         v_req );
x_login            := xm.f_json_text('UserLogin',        v_req );
x_password         := xm.f_json_text('PasswordHash',     v_req );

x_person_note      := xm.f_json_text('UserNote',         v_req );
x_person_code      := xm.f_json_text('UserCode',         v_req );
x_person_rfid      := xm.f_json_text('UserRfid',         v_req );
x_person_barcode   := xm.f_json_text('UserBarcode',      v_req );
x_person_passport  := xm.f_json_text('UserPassport',     v_req );

x_tag              := xm.f_json_text('UserTag',         v_req );
x_service          := xm.f_json_text('UserService',     v_req );

CALL xm.p_user_insert_inner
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
vd_birth  => x_d_birth,  

vi_unit    => x_id_unit,
vi_gen     => x_id_gender,
vi_status  => x_id_status,
vi_country => x_id_country,
vi_pos     => x_id_position,
vi_cat     => x_id_category,
vi_nat     => x_id_nation,

vi_resp      => x_id_resp,
vi_service   => x_is_service,

vx_person_sn => x_person_sn,
vx_person_fn => x_person_fn,
vx_person_pn => x_person_pn,

vx_salt      => x_salt,
vx_login     => x_login,
vx_pwd       => x_password,

vx_note      => x_person_note,
vx_code      => x_person_code,
vx_rfid      => x_person_rfid,
vx_bar       => x_person_barcode,
vx_passport  => x_person_passport,
vx_tag       => x_tag,
vx_service   => x_service
);

o_res := xm.f_add_collection_if_no_error(o_error, o_res, x_pak, 1, 1, 'Person', 'Person', 'One person');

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
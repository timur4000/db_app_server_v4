CREATE PROCEDURE xm.p_user_personal_data_delete(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_id_event    BIGINT   := 0; b_access BOOLEAN;
 x_proc        TEXT     := 'xm.p_user_personal_data_delete'; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_person   INTEGER;
 vi_reg        BIGINT; 
 vi_entity     INTEGER;
 vx_entity     TEXT := cx.entity_person(); 
  
BEGIN
/* =================================================================================================================================================== */
CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

vi_entity    := xm.f_get_id_entity( vx_entity, true );
x_id_person  := xm.f_json_get_id_person(v_req);

b_access := ro.is_deputy(i_invoker) OR ro.is_hr_chief(i_invoker) OR ro.is_sec_admin(i_invoker);

IF b_access = false  THEN
  b_access  := ro.is_hr_manager(i_invoker, x_id_person);
END IF;

if (b_access = false) then
  o_error := 60009; x_msg := 'You do not have permission to delete personal user account information';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;



IF x_id_person <= 0 THEN
  o_error  := 60001;  x_msg  := 'You did not select any person';
  o_res    := xm.f_return_code(o_error, x_id_person, 0, x_msg, x_note, v_req, x_pak);
RETURN; END IF;

IF EXISTS(select * from xm.h_person where id_person = x_id_person AND f_login = xn.text_sys_builtin_administrator()) THEN
  o_error  := 60001;  x_msg := 'You are not allowed to delete built-in administrator account data';
  o_res    := xm.f_return_code(o_error, x_id_person, 0, x_msg, x_note, v_req, x_pak);
RETURN; END IF;

if not exists(select * from xm.h_person where id_person > 0 and id_person = x_id_person) THEN
  o_error   := 60005;  x_msg  := 'User does not exist';  x_note := 'ID = ' || x_id_person::TEXT;
  o_res     := xm.f_return_code(o_error, x_id_person, 0, x_msg, x_note, v_req, x_pak);
RETURN; END IF;

if x_id_person = i_invoker then
  o_error   := 60052;  x_msg := 'It is not allowed to delete your own personal information';
  o_res     := xm.f_return_code(o_error, x_id_person, 0, x_msg, x_note, v_req, x_pak);
RETURN; END IF;

if not exists(select * from xm.h_person where id_person > 0 and id_person = x_id_person and id_status = cn.status_deleted() ) THEN
  o_error   := 60052;
  x_msg     := 'Deleting personal data is only possible for those persons whose status is set to "deleted"';
  x_note    := 'You must first set the status for this person to "deleted"';
  o_res     := xm.f_return_code(o_error, x_id_person, 0, x_msg, x_note, v_req, x_pak);
RETURN; END IF;

x_com := xm.f_get_person_name(i_lang, x_id_person);



UPDATE xm.h_person

SET
  
  f_login     = x_empty,
  f_salt_hash = x_empty,
  f_pwd_hash  = x_empty,
  f_passport  = x_empty,
  f_bar       = x_empty,
  f_rfid      = x_empty,
  f_code      = x_empty,
  f_tag       = x_empty,
  f_service   = x_empty,

  id_unit     = 0, id_gen = 0, id_pos = 0, id_country = 0, id_staff = 0, id_nat = 0,   d_birth = '19010101'::DATE

WHERE id_person > 0 AND id_person = x_id_person RETURNING id_reg INTO vi_reg;

UPDATE xm.h_person_txt SET person_sn = '?'::TEXT, person_fn = '?'::TEXT, person_pn = '?'::TEXT, f_note = x_empty, f_service = x_empty WHERE id_person = x_id_person;

DELETE FROM xm.t_text_prop WHERE  id_entity = vi_entity AND id_object = x_id_person;


call xm.p_attachment_delete_inner ---- Удалим все файлы-вложения данной личности ----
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
  
    vi_attachment := 0,
    vi_reg        := vi_reg,
    vx_entity     := vx_entity,
    vi_object     := x_id_person
);


UPDATE xm.h_event_person_txt
SET
  f_login   = '?'::TEXT,
  person_sn = '?'::TEXT,
  person_fn = '?'::TEXT,
  person_pn = '?'::TEXT
WHERE id_person_event = (select id_person_event FROM xm.h_event_person where id_person = x_id_person);



DELETE FROM xm.h_absence         WHERE id_person = x_id_person;
DELETE FROM xm.k_role_person     WHERE id_person = x_id_person;
DELETE FROM xm.sc_access         WHERE id_person = x_id_person;
DELETE FROM xm.k_permissions_wms WHERE id_person = x_id_person;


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

    vi_person => x_id_person,

    vi_status => 0,
    vi_gen    => 0,
    vi_cat    => 0,
    vi_pos    => 0,
    vi_unit   => 0,
    vi_role   => 0,

    vi_age_min       => 0,
    vi_age_max       => 0,
    vi_has_login     => 0,
  
    vi_person_acc    => 1,
    vi_service_acc   => 1,
  
    vi_count         => 0,
    vi_offset        => 0,
    vi_limit         => 0,
    vx_login         => x_empty,
    vx_person_sn     => x_empty,
    vx_person_fn     => x_empty,
    vx_person_code   => x_empty,
    vx_person_bar    => x_empty,
    vx_person_rfid   => x_empty
);


o_error  := 0;

x_msg    := 'Personal data has been deleted';
x_note   := 'Your request has been completed';

o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);

o_res    := xm.f_return_code_add(o_res,  x_pak, 1, 1, 0, 'Person', 'Person', 'List of persons');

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
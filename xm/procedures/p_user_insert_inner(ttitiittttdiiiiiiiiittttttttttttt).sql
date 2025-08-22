CREATE PROCEDURE xm.p_user_insert_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vd_birth date, IN vi_unit integer, IN vi_gen integer, IN vi_status integer, IN vi_country integer, IN vi_pos integer, IN vi_cat integer, IN vi_nat integer, IN vi_resp integer, IN vi_service integer, IN vx_person_sn text, IN vx_person_fn text, IN vx_person_pn text, IN vx_salt text, IN vx_login text, IN vx_pwd text, IN vx_note text, IN vx_code text, IN vx_rfid text, IN vx_bar text, IN vx_passport text, IN vx_tag text, IN vx_service text)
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
 x_proc        TEXT     := 'xm.p_user_insert_inner'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_person   INTEGER;
 x_id_reg      BIGINT;

 b_human       BOOLEAN := TRUE;
 b_robot       BOOLEAN := FALSE;
 b_reg         BOOLEAN := FALSE;
 b_access      BOOLEAN := FALSE;

 v_code_entity  TEXT := cx.entity_person();  ---- ! ! ! ! ! ! ! ---- 

BEGIN
/* =================================================================================================================================================== */
CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_human        := (vi_service = 0);
b_robot        := NOT b_human;

vx_bar         := fx.not_null(vx_bar);
vx_tag         := fx.not_null(vx_tag);
vx_pwd         := fx.not_null(vx_pwd);
vx_rfid        := fx.not_null(vx_rfid);
vx_salt        := fx.not_null(vx_salt);
vx_note        := fx.not_null(vx_note);
vx_code        := fx.not_null(vx_code);
vx_login       := fx.not_null(vx_login);


vx_service     := fx.not_null(vx_service);
vx_passport    := fx.not_null(vx_passport);

vx_person_sn   := fx.not_null(vx_person_sn);
vx_person_fn   := fx.not_null(vx_person_fn);
vx_person_pn   := fx.not_null(vx_person_pn);

vi_pos         := fn.non_negative(vi_pos);
vi_cat         := fn.non_negative(vi_cat);
vi_nat         := fn.non_negative(vi_nat);
vi_gen         := fn.non_negative(vi_gen);

vi_resp        := fn.non_negative(vi_resp);
vi_unit        := fn.non_negative(vi_unit);
vi_status      := fn.non_negative(vi_status);
vi_service     := fn.non_negative(vi_service);
vi_country     := fn.non_negative(vi_country);

b_access :=
  ro.is_deputy(i_invoker)   OR
  ro.is_hr_chief(i_invoker) OR
  ro.is_sec_admin(i_invoker);

IF b_access = false  THEN
  b_access  := ro.is_hr_manager_of_unit(i_invoker, vi_unit);
END IF;

if (b_access = false) then
  o_error := 60009;
  x_msg   := 'You have no permission to add a new user account';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;


IF b_robot THEN
   vi_nat       := 0;
   vi_gen       := 0;
   vi_country   := 0;
   vd_birth     := '01.01.1901'::DATE;
   vx_passport  := x_empty;
   vx_person_sn := x_empty;
   vx_person_fn := x_empty;
   vx_person_pn := x_empty;
ELSE 
   vi_resp := 0;
END IF;


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF vi_status = cn.status_unknown() THEN
  vi_status = cn.status_active(); ---- Новый пользователь не должен создаваться со статусом "unknown" ----
end if;

IF vi_status = cn.status_deleted() THEN
  vi_status = cn.status_unknown(); ---- Новый пользователь не должен создаваться со статусом "удалён" ----
end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if (vx_login != x_empty) then
  vx_login := fx.remove_non_alpha_num(vx_login);
end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if (vx_person_sn = x_empty) AND (b_human) then
  x_msg   := 'Last name of the person must not be empty';
  o_error := 60001;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if (vx_person_fn = x_empty) AND (b_human) then
  x_msg   := 'First name of the person must not be empty';
  o_error := 60001;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if (vx_login = x_empty) then ---- Создаётся запись о человеке без логина и пароля ----
  vx_pwd := x_empty; vx_salt := x_empty;
end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if exists(select * from xm.h_person where f_login = vx_login and vx_login != x_empty) then
  x_msg   := 'The login you specified already exists';
  o_error := 60043;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
  return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if vx_login = xn.text_sys_builtin_administrator() then
  x_msg   := 'You cannot use the built-in administrator account name';
  o_error := 60001;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF b_robot AND NOT EXISTS(select * from xm.v_person_not_deleted_v1 where "IdPerson" > 0 AND "IdPerson" = vi_resp) THEN
  x_msg   := 'You have not specified a person responsible for the service account you are creating';
  o_error := 60041;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------




---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_rfid != x_empty) and EXISTS(select * from xm.h_person where f_rfid = vx_rfid) THEN
  x_msg    := 'The RFID tag you specified is already in use by another person';
  o_error := 60043;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/*
IF LENGTH(x_person_rfid) > 0 and EXISTS(select * from bba.t_item where rfid_tag = x_person_rfid) THEN
    o_error := 60043;
    x_msg    := 'The RFID tag you specified has already been assigned to the book';
    v_output := xm.f_return_code(o_error, i_invoker, x_msg, x_note, v_json, x_package);
return; end if;
*/
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_bar != x_empty) and EXISTS(select * from xm.h_person where f_bar = vx_bar) THEN
  x_msg    := 'The value of the barcode you specified is already in use by another person';
  o_error := 60043;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_code != x_empty) and EXISTS(select * from xm.h_person where f_code = vx_code) THEN
  x_msg    := 'The value of the person code you specified is already in use by another person';
  o_error := 60043;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_robot) AND NOT EXISTS(select * from xm.h_person where id_person = vi_resp and id_person > 0 and id_status != cn.status_deleted()) THEN
  x_msg    := 'The ID of the responsible person is incorrect';
  x_note   := 'The person responsible for the account you are creating was not found using the ID you provided';
  x_com    := 'ID of the responsible person = ' || vi_resp::TEXT;
  o_error  := 60001;
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_robot) AND (fb.can_be_responsible_for_another_account(vi_resp, true, false) = FALSE) THEN
  /*
  Пользователь указал ID_PERSON = vi_resp который является служебной учётной записью.
  Попробуем заменить это значение на "хозяина" записи с ID_PERSON = vi_resp; 
  */
  SELECT id_resp INTO vi_resp FROM xm.h_person WHERE id_person = vi_resp AND id_person > 0;
end if;

IF (b_robot) AND (fb.can_be_responsible_for_another_account(vi_resp, true, false) = FALSE) THEN

  x_msg    := 'The ID of the responsible person is incorrect';
  x_note   := 'The ID of the responsible person you specify refers to a service account or a deleted person';
  x_com    := 'ID of the responsible person = ' || vi_resp::TEXT;

  o_error  := 60041;
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);

return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------



x_id_reg := xm.f_create_new_id_reg(0, v_code_entity);

INSERT INTO
xm.h_person
(
 id_status,
 id_unit,
 id_pos,
 id_staff,
 id_gen,
 id_country,
 id_nat,
 id_resp,
 id_reg,
 flag_sa,
 d_birth,
 f_login,
 f_pwd_hash,
 f_salt_hash,
 f_bar,
 f_rfid,
 f_passport,
 f_code,
 f_tag,
 f_service
)
VALUES
(
 vi_status,
 vi_unit,
 vi_pos,
 vi_cat,
 vi_gen,
 vi_country,
 vi_nat,
 vi_resp,
 x_id_reg,
 b_robot, ---- fb.convert_integer_to_boolean(vi_service),
 vd_birth,
 vx_login,
 vx_pwd,
 vx_salt,
 vx_bar,
 vx_rfid,
 vx_passport,
 vx_code,
 vx_tag,
 x_empty
) RETURNING id_person INTO x_id_person;

INSERT INTO xm.h_person_txt
(id_person,              id_lang,         person_sn,              person_fn,               person_pn,              f_note,          f_service)
VALUES
(x_id_person, i_lang, vx_person_sn, vx_person_fn, vx_person_pn, vx_note, vx_service);

b_reg := xm.f_register_id_object_after_creating(x_id_reg, 0, v_code_entity, x_id_person, true);
   

call xm.p_user_select_inner ---- Выбираем только что созданного пользователя ----
(
o_list    := o_list,
o_res     := o_res,
o_error   := o_error,
v_info    := v_info,
i_invoker := i_invoker,
i_lang    := i_lang,
v_lang    := v_lang,
v_key     := v_key,
v_req     := x_req,
v_code    := v_code,
vi_person := x_id_person
);

o_error := 0;
o_res   := xm.f_return_code  (o_error, x_id_person, 0, x_empty, x_empty, v_req, x_empty, x_com);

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
  v_code_request => x_empty,

  v_request      => x_req,
  v_module       => x_proc,

  v_state        => x_state,
  v_exc          => x_exc,
  v_table        => x_table,
  v_id_event     => x_id_event
  );

 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$$;
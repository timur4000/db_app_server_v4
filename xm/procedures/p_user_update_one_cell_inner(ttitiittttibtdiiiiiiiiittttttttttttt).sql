CREATE PROCEDURE xm.p_user_update_one_cell_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_person integer, IN vi_reg bigint, IN vx_column_name text, IN vd_birth date, IN vi_unit integer, IN vi_gen integer, IN vi_status integer, IN vi_country integer, IN vi_pos integer, IN vi_cat integer, IN vi_nat integer, IN vi_resp integer, IN vi_empty integer, IN vx_person_sn text, IN vx_person_fn text, IN vx_person_pn text, IN vx_salt text, IN vx_login text, IN vx_pwd text, IN vx_note text, IN vx_code text, IN vx_rfid text, IN vx_bar text, IN vx_passport text, IN vx_tag text, IN vx_service text)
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
 x_id_event    BIGINT   := 0; b_access BOOLEAN;
 x_proc        TEXT     := 'xm.p_user_update_one_cell_inner'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_person   INTEGER;
 x_error       INTEGER;
 b_human       BOOLEAN := TRUE;
 b_robot       BOOLEAN := FALSE;
 vx_entity     TEXT := cx.entity_person(); 

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_hr_chief(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_deputy (i_invoker) OR ro.is_hr_manager(i_invoker);

IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to change properties of user accounts';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;



o_list  := cx.empty_json_collection();
o_res   := xm.f_return_code(o_error);

b_human := (vi_resp = 0);
b_robot := NOT b_human;

vx_bar    := fx.not_null(vx_bar);
vx_rfid   := fx.not_null(vx_rfid);
vx_login  := fx.not_null(vx_login);
vx_salt   := fx.not_null(vx_salt);
vx_pwd    := fx.not_null(vx_pwd);
vx_note   := fx.not_null(vx_note);
vx_code   := fx.not_null(vx_code);
vx_tag    := fx.not_null(vx_tag);

vx_service     := fx.not_null(vx_service);
vx_passport    := fx.not_null(vx_passport);

vx_person_sn   := fx.not_null(vx_person_sn);
vx_person_fn   := fx.not_null(vx_person_fn);
vx_person_pn   := fx.not_null(vx_person_pn);

vi_pos         := fn.non_negative(vi_pos);
vi_cat         := fn.non_negative(vi_cat);
vi_nat         := fn.non_negative(vi_nat);
vi_gen         := fn.non_negative(vi_gen);
vi_country     := fn.non_negative(vi_country);

vi_resp        := fn.non_negative(vi_resp);
vi_unit        := fn.non_negative(vi_unit);
vi_status      := fn.non_negative(vi_status);
vi_empty       := fn.non_negative(vi_empty); ---- Если =1 то изменить свойство персоны разрешено только в случае если оно было пустым ----

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------

if (vi_reg != 0) THEN
  SELECT id_person INTO vi_person FROM xm.h_person WHERE id_reg = vi_reg and id_person > 0;
END IF;
    
IF NOT EXISTS(select * from xm.h_person where id_person = vi_person and id_person > 0) THEN
  x_msg   := 'The person you specified is not found'; x_note  := 'Person ID = ' || vi_person::TEXT; x_com   := 'Registration ID = ' || vi_reg::TEXT;
  o_error := 60001; o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_empty, x_com);
return; end if;

IF NOT EXISTS(select * from xm.h_person_txt WHERE id_person = vi_person AND id_lang = i_lang) THEN ---- Свойства, требующие локализации. Если запись не существует, то добавим её ----
 insert into xm.h_person_txt(id_person, id_lang, person_sn, person_fn, person_pn, f_note, f_service)
 VALUES
   (vi_person, i_lang, x_empty, x_empty, x_empty, x_empty, x_empty);
END IF;

call xm.p_user_select_inner ---- Выбираем персону, одно свойство которой намеревается обновить пользователь ----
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
  
    vi_person := vi_person
);
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---- Начиная с этого момента процедура в любом случае вернёт данные, содержащие коллекцию (даже при ошибке), состоящую из одного элемента типа Person -----
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'SurName' THEN
  IF (vx_person_sn != x_empty) THEN
    UPDATE xm.h_person_txt SET person_sn = vx_person_sn WHERE id_person = vi_person AND id_lang = i_lang;
  ELSE
    o_error := 60041; x_msg := 'A surname of a person cannot be empty'; x_note := 'You did not give a surname of a person';
  END IF;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'FirstName'   THEN
  IF (vx_person_fn != x_empty) THEN
    UPDATE xm.h_person_txt SET person_fn = vx_person_fn WHERE id_person = vi_person AND id_lang = i_lang;
  ELSE
    o_error := 60041; x_msg   := 'A first name of a person cannot be empty'; x_note := 'You did not give a first name of a person';
  END IF;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'Patronymic'   THEN
    UPDATE xm.h_person_txt SET person_pn = vx_person_pn WHERE id_person = vi_person AND id_lang = i_lang;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserNote'     THEN
  UPDATE xm.h_person_txt SET f_note = vx_note WHERE id_person = vi_person AND id_lang = i_lang;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserService'    THEN
  UPDATE xm.h_person_txt SET f_service = vx_service WHERE id_person = vi_person AND id_lang = i_lang;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserPassport'   THEN
  UPDATE xm.h_person SET f_passport = vx_passport WHERE id_person = vi_person;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name = 'IdStatus' THEN

  if vi_person = i_invoker then  o_error := 60001; x_msg := 'It is not allowed to change your own status';   end if;

  if exists ( select * from xm.h_person where id_person = vi_person and f_login = xn.text_sys_builtin_administrator() ) then
    o_error := 60052;  x_msg  := 'You cannot change the status of the built-in administrator account';
  end IF;

  if o_error = 0 then
    UPDATE xm.h_person SET id_status = vi_status WHERE id_person = vi_person AND id_person != i_invoker AND f_login != xn.text_sys_builtin_administrator();
  end if;

END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserLogin' THEN ---- Смена логина пользователя ----

    if vx_login != x_empty AND LENGTH(vx_login) < 2 then
      o_error := 60041; x_msg := 'The login you specified is too short';
    end if;
  
    if EXISTS(select * from xm.h_person where f_login = vx_login AND f_login != x_empty) then
        o_error := 60043; x_msg := 'The login you specified already exists';
    end if;

    if vx_login = xn.text_sys_builtin_administrator()  then
        o_error := 60052; x_msg := 'You cannot use the built-in administrator account name';
    end if;

    if EXISTS(select * from xm.h_person where f_login = xn.text_sys_builtin_administrator() AND id_person = vi_person ) then
        o_error := 60052; x_msg := 'You cannot edit the name of the built-in administrator account';
    end if;


    if o_error = 0 AND vx_login = x_empty AND EXISTS(select * from xm.h_person where f_login != x_empty) then
      ---- Администратор хочет удалить логин у пользователя ----
      UPDATE xm.h_person SET f_login = vx_login WHERE id_person = vi_person AND f_login != xn.text_sys_builtin_administrator() AND vx_login != xn.text_sys_builtin_administrator();
    end if;
    

    if o_error = 0 then
        UPDATE xm.h_person SET f_login = vx_login WHERE id_person = vi_person AND f_login != xn.text_sys_builtin_administrator() AND vx_login != xn.text_sys_builtin_administrator();
    end if;

END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'IdResp' THEN

  IF o_error = 0 AND vi_resp != 0 AND EXISTS(select * from xm.h_person where id_resp = vi_person) then
    ---- Нельзя установить для данной записи ответственного, если данная запись (vi_person) назначена человеку и он уже сам назначен ответственным за какую-то другую запись ----
    o_error := 60052; x_msg := 'This property can only be set for service accounts';
    x_note  := 'The account you specified corresponds to a person';
  END IF;

  IF o_error = 0 AND vi_resp != 0 AND fb.is_service_account(vi_person) = FALSE then
    ---- Нельзя установить для данной записи ответственного, если данная запись (vi_person) не является служебной ----
    o_error := 60052; x_msg := 'This property can only be set for service accounts';
    x_note  := 'The account you specified is not a service account';
  END IF;

  IF o_error = 0 AND fb.can_be_responsible_for_another_account(vi_resp, true, true) = FALSE THEN
    o_error := 60052; x_msg := 'The account you have specified cannot be designated as a responsible person';
    x_note  := 'A service account cannot be set as a responsible person';
  END IF;

  UPDATE xm.h_person SET id_resp = vi_resp WHERE id_person = vi_person;

END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserTag' THEN
  UPDATE xm.h_person SET f_tag = vx_tag WHERE id_person = vi_person;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserService' THEN
  UPDATE xm.h_person SET f_service = vx_service WHERE id_person = vi_person;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'PasswordHash' THEN ---- Смена пароля пользователя ----
  UPDATE xm.h_person SET f_pwd_hash = vx_pwd, f_salt_hash = vx_salt WHERE id_person = vi_person;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'IdPosition' THEN
  UPDATE xm.h_person SET id_pos = vi_pos WHERE id_person = vi_person;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'IdCategory' THEN
  UPDATE xm.h_person SET id_staff = vi_cat WHERE id_person = vi_person;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'IdNationality' THEN
  UPDATE xm.h_person SET id_nat = vi_nat WHERE id_person = vi_person;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'IdGender' THEN
  UPDATE xm.h_person SET id_gen = vi_gen WHERE id_person = vi_person;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'DateBirth' THEN
  UPDATE xm.h_person SET d_birth = vd_birth WHERE id_person = vi_person;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserRfid' then

  IF (vx_rfid != x_empty) and EXISTS(select * from xm.h_person where id_person != vi_person and f_rfid = vx_rfid) THEN
    o_error := 60043; x_msg := 'The value of the RFID tag you specified is already in use by another person';
    o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
    o_res   := xm.f_return_code_add (o_res, o_list, 1, 1, 0, vx_entity, vx_entity, 'Person');
  return; end if;

/* Проверка в общей таблице RFID тэгов
  IF (vx_rfid != x_empty) and EXISTS(select * from xm.t_rfid_tag where rfid_tag = x_person_rfid) THEN
    o_error := 60043; x_msg    := 'The value of the RFID tag you specified is already in use by another object';
    o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_package);
  return; end if;
*/


/*    Проверка в таблице книг
      IF LENGTH(x_person_rfid) > 0 and EXISTS(select * from bba.t_item where rfid_tag = x_person_rfid) THEN
      x_id_msg := 60043;
      x_msg    := 'The RFID tag you specified has already been assigned to the book';
      v_output := xm.f_return_code(x_id_msg, x_id_object, x_msg, x_note, v_json, x_package);
     return; end if;
*/

  IF fb.convert_integer_to_boolean(vi_empty) AND EXISTS(select * from xm.h_person where id_person = vi_person and f_rfid != x_empty) then
    o_error  := 60052;
    x_msg    := 'The new RFID tag is not saved because the object already has an RFID tag';
    o_res    := xm.f_return_code(o_error, vi_person, 0, x_msg, x_note, v_req, x_pak);
    o_res    := xm.f_return_code_add (o_res, o_list, 1, 1, 0, vx_entity, vx_entity, 'Person');
  return; end if;

  IF LENGTH(vx_rfid) > 4 and not EXISTS(select * from xm.h_person where id_person != vi_person and f_rfid = vx_rfid) THEN
    UPDATE xm.h_person SET f_rfid = vx_rfid WHERE id_person = vi_person;
  end if;

  IF ( vx_rfid = x_empty ) OR ( LENGTH(vx_rfid) <= 4 ) THEN
    UPDATE xm.h_person SET f_rfid = x_empty WHERE id_person = vi_person;
  end if;

end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserBarcode' then

  IF (vx_rfid != x_empty) and EXISTS(select * from xm.h_person where id_person != vi_person and f_bar = vx_bar) THEN
    o_error := 60043; x_msg := 'The value of the barcode you specified is already in use by another person';
    o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
    o_res   := xm.f_return_code_add (o_res, o_list, 1, 1, 0, vx_entity, vx_entity, 'Person');
  return; end if;

  IF fb.convert_integer_to_boolean(vi_empty) AND EXISTS(select * from xm.h_person where id_person = vi_person and f_bar != x_empty) then
    o_error  := 60052;
    x_msg    := 'The new barcode is not saved because the object already has a barcode';
    o_res    := xm.f_return_code(o_error, vi_person, 0, x_msg, x_note, v_req, x_pak);
    o_res    := xm.f_return_code_add (o_res, o_list, 1, 1, 0, vx_entity, vx_entity, 'Person');
  return; end if;

  IF LENGTH(vx_bar) > 4 and not EXISTS(select * from xm.h_person where id_person != vi_person and f_bar = vx_bar) THEN
    UPDATE xm.h_person SET f_bar = vx_bar WHERE id_person = vi_person;
  end if;

  IF ( vx_bar = x_empty ) OR ( LENGTH(vx_bar) <= 4 ) THEN
    UPDATE xm.h_person SET f_bar = x_empty WHERE id_person = vi_person;
  end if;

end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'UserCode' then

  IF (vx_code != x_empty) and EXISTS(select * from xm.h_person where id_person != vi_person and f_code = vx_code) THEN
    o_error := 60043; x_msg := 'The value of the person code you specified is already in use by another person';
    o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
    o_res   := xm.f_return_code_add (o_res, o_list, 1, 1, 0, vx_entity, vx_entity, 'Person');
  return; end if;

  IF fb.convert_integer_to_boolean(vi_empty) AND EXISTS(select * from xm.h_person where id_person = vi_person and f_code != x_empty) then
    o_error := 60052; x_msg := 'The new person code is not saved because the person already has a person code';
    o_res   := xm.f_return_code(o_error, vi_person, 0, x_msg, x_note, v_req, x_pak);
    o_res   := xm.f_return_code_add (o_res, o_list, 1, 1, 0, vx_entity, vx_entity, 'Person');
  return; end if;

  IF LENGTH(vx_code) > 0 and not EXISTS(select * from xm.h_person where id_person != vi_person and f_code = vx_code) THEN
    UPDATE xm.h_person SET f_code = vx_code WHERE id_person = vi_person;
  end if;

  IF ( vx_code = x_empty )  THEN
    UPDATE xm.h_person SET f_code = x_empty WHERE id_person = vi_person;
  end if;

end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'IdUnit' THEN

  if exists(select * from xm.h_person where id_person = vi_person and id_unit = vi_unit) then
    o_error := 60041; x_msg := 'The new value is the same as the current one';
  end if;

  if o_error = 0 then
    UPDATE xm.h_person SET id_unit = vi_unit WHERE id_person = vi_person;
  end if;

END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF o_error = 0 AND vx_column_name = 'IdCountry' THEN

  if exists(select * from xm.h_person where id_person = vi_person and id_country = vi_country) then
    o_error := 60041; x_msg := 'The new value is the same as the current one';
  end if;

  if o_error = 0 then
    UPDATE xm.h_person SET id_country = vi_country WHERE id_person = vi_person;
  end if;

END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------


    
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
call xm.p_user_select_inner ---- Выбираем персону, одно свойство которой хотел обновить пользователь (если o_error = 0 то он уже обновил данные персоны) ----
(
o_list    := o_list,
o_res     := o_res,
o_error   := x_error,
v_info    := v_info,
i_invoker := i_invoker,
i_lang    := i_lang,
v_lang    := v_lang,
v_key     := v_key,
v_req     := x_req,
v_code    := v_code,
vi_person := vi_person
);

o_res   := xm.f_return_code     (o_error, x_id_person, 0, x_msg, x_note, v_req, x_empty, x_com);
o_res   := xm.f_return_code_add (o_res, o_list, 1, 1, 0, vx_entity, vx_entity, 'Person');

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
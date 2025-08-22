CREATE PROCEDURE xm.p_role_change_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_person integer, IN vi_role integer, IN grant_role boolean)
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
 x_proc        TEXT     := 'xm.p_role_change_inner'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

o_list := cx.empty_json_collection();

call xm.p_role_select_inner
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

vi_person := vi_person
);

b_access := ro.is_admin_or_deputy(i_invoker) OR ro.is_sec_admin(i_invoker);

IF b_access = false then
  o_error := 60009;
  x_msg := 'You do not have permission to perform this action';
  x_note := 'You must have security administrator authority to assign and remove roles';
  o_res := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;







---- Не найдена учётная запись персоны!
IF fb.person_not_exists(FALSE,vi_person)  THEN
  o_error := 60001; x_msg := 'The user account with the specified ID does not exist'; o_res := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;

---- Не найдена роль!
IF (fb.classifier_item_exists(FALSE, 'role', vi_role) = FALSE) THEN
  o_error := 60001; x_msg := 'The role with the specified ID does not exist'; x_note := 'Role ID = ' || vi_role::TEXT;
  o_res := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;



---- Данная роль уже имеется у данной учётной записи!
IF grant_role AND EXISTS(select * from xm.k_role_person WHERE id_person = vi_person AND id_role = vi_role) THEN
  o_error := 60052; x_msg := 'The role with the specified ID has already been assigned to the specified account'; x_note := 'Role ID = ' || vi_role::TEXT;
  o_res := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;


---- Данная роль уже имеется у данной учётной записи!
IF grant_role = FALSE  AND NOT EXISTS(select * from xm.k_role_person WHERE id_person = vi_person AND id_role = vi_role) THEN
  o_error := 60052; x_msg := 'The role with the specified ID was not assigned to the specified account';
  o_res := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;


---- Пользователь назначает или удаляет роль у себя самого! Это нарушение!
IF i_invoker = vi_person THEN
  o_error := 60052;
  x_msg := CASE WHEN grant_role THEN 'It is forbidden to assign roles to yourself' ELSE 'It is forbidden to revoke roles from yourself' END;
  o_res := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;


---- Пользователь назначает роль тому, у кого уже имеется роль "Администратор" !
IF grant_role AND EXISTS(select * from xm.k_role_person where id_person = vi_person AND id_role = ro.id_s_admin()) THEN
  o_error := 60052;
  x_msg   := 'If an account has the "Administrator" role, it cannot be assigned other roles';
  o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;


---- Пользователь назначает роль "Администратор" тому, у кого уже имеются другие роли !
IF grant_role AND vi_role = ro.id_s_admin() AND EXISTS(select * from xm.k_role_person where id_person = vi_person) THEN
  o_error := 60052;
  x_msg   := 'You cannot assign the "Administrator" role to a person if that person has other roles';
  o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
RETURN; END IF;




IF grant_role THEN
  INSERT INTO xm.k_role_person (id_person, id_role) VALUES (vi_person, vi_role);
ELSE
  DELETE FROM xm.k_role_person WHERE id_person = vi_person AND id_role = vi_role;
END IF;


call xm.p_role_select_inner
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

vi_person := vi_person
);

o_res  := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);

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
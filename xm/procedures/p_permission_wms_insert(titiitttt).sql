CREATE PROCEDURE xm.p_permission_wms_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE ----   Добавить или обновить запись в таблице xm.k_wms_permissions ----

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'xm.p_permission_wms_insert';   b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_active        INTEGER := cn.status_active();
 vx_entity          TEXT    := cx.ce_permission();
 x_mode             TEXT    := 'INSERT';

 x_id_row           BIGINT;
 x_id_person        INTEGER;
 x_id_location      INTEGER;
 x_id_permission    INTEGER;
 x_id_status        INTEGER;
 z_id_status        INTEGER;

 x_line_location    TEXT;
 x_line_permission  TEXT;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_mode           := xm.f_request_mode_insert_or_update(v_req);

b_access         := ro.is_deputy(i_invoker) OR ro.is_w_chief(i_invoker);

x_id_row         := xm.f_json_nn_int8 ('IdRow',v_req);
x_id_person      := xm.f_get_id_person_from_json (v_req);

x_id_location    := xm.f_json_nn_int4 ('IdLocation',  v_req);
x_id_permission  := xm.f_json_nn_int4 ('IdPermission',v_req);
x_id_status      := xm.f_json_nn_int4 ('IdStatus',    v_req);

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_access = false) then
  o_error  := 60009;
  x_msg    := 'You do not have permission to grant or modify user privileges for warehouses';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------





---------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_mode = 'INSERT' AND x_id_status = 0 THEN
  x_id_status := x_id_active;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_mode = 'INSERT' AND x_id_status != 0 AND x_id_status != x_id_active THEN
  x_id_status := cn.status_locked();
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if x_mode = 'INSERT' AND NOT EXISTS(select * from xc.c_permission WHERE id_object > 0 AND id_object = x_id_permission AND f_code ilike ( cx.permission_prefix_wms() || '%' ) ) then
  o_error  := 60041;
  x_msg    := 'You have specified an incorrect value for the privilege ID';
  o_res    := xm.f_return_code(o_error, x_id_permission,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if x_mode = 'INSERT' AND NOT EXISTS(select * from xm.h_person WHERE id_person > 0 AND id_person = x_id_person AND id_status != cn.status_deleted() ) then
  o_error  := 60041;
  x_msg    := 'You have specified an incorrect person ID';
  o_res    := xm.f_return_code(o_error, x_id_person,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if x_mode = 'INSERT' AND NOT EXISTS(select * from xc.c_location WHERE id_object > 0 AND id_object = x_id_location ) then
  o_error  := 60041;
  x_msg    := 'You have specified an incorrect location ID';
  o_res    := xm.f_return_code(o_error, x_id_location,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if x_mode = 'INSERT' AND ro.is_w_chief(x_id_person) then
  o_error  := 60041;
  x_msg    := 'The person you mentioned is the chief warehouse manager';
  x_note   := 'No privileges should be added explicitly for the user who is the chief warehouse manager';
  o_res    := xm.f_return_code(o_error, x_id_location,  0,x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------

IF (x_mode = 'UPDATE') THEN

  SELECT id_person, id_location, id_permission, id_status INTO x_id_person, x_id_location, x_id_permission, z_id_status FROM xm.k_permissions_wms WHERE id_row > 0 AND id_row = x_id_row;

END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_id_status != x_id_active AND EXISTS(SELECT * FROM xc.c_permission WHERE id_parent = x_id_permission) THEN
  o_error  := 60052;
  x_msg    := 'To block access, you should specify a specific privilege rather than a generalized privilege';
  x_note   := 'Generalized privileges can only be used to grant access but not to block access';
  o_res    := xm.f_return_code(o_error, x_id_row,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (x_mode = 'UPDATE' and  ( (x_id_person IS NULL) OR (x_id_location IS NULL) OR (x_id_permission IS NULL) ) ) THEN
  o_error  := 60019;
  x_msg    := 'Could not find the record you specified';
  x_note   := 'You have specified an incorrect record ID';
  o_res    := xm.f_return_code(o_error, x_id_row,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if x_mode = 'INSERT' AND EXISTS( select * from xm.k_permissions_wms WHERE id_person = x_id_person AND id_location = x_id_location AND id_permission = x_id_permission ) then
  o_error  := 60042;
  x_msg    := 'This user already has the privilege you specified';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------




SELECT line_parent INTO x_line_location   FROM xc.v_location_s2    WHERE id_object = x_id_location;
SELECT line_parent INTO x_line_permission FROM xc.v_permission_s2  WHERE id_object = x_id_permission;

/*
 if x_mode = 'INSERT' AND ---- Та же самая проверка, с учётом вложенности складов и разрешений ----
 EXISTS
   (
     select * from xm.v_permissions_wms a1
     inner join xc.v_location_s2        a2 ON a1.id_location   = a2.id_object
     inner join xc.v_permission_s2      a3 ON a1.id_permission = a3.id_object

     WHERE
       
       a1.id_person     = x_id_person
       AND
       x_line_location    ILIKE (a2.line_parent || '%')
       AND
       x_line_permission  ILIKE (a3.line_parent || '%')
   )
THEN ---- Пользователь уже имеет данную привилегию с учётом ВЛОЖЕННОСТИ СКЛАДОВ и самих ПРИВИЛЕГИЙ ----

  o_error  := 60052;

  x_msg    := 'The user already has a privilege that includes the privilege you specified';
  x_note   := 'When working with privileges, the hierarchical structure of the warehouse list and privilege list should be taken into account';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);

RETURN; END IF;
*/
---------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (x_mode = 'UPDATE' and  ( (x_id_person IS NULL) OR (x_id_location IS NULL) OR (x_id_permission IS NULL) ) ) THEN
  o_error  := 60019;
  x_msg    := 'Could not find the record you specified';
  x_note   := 'You have specified an incorrect record ID';
  o_res    := xm.f_return_code(o_error, x_id_row,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if (x_mode = 'UPDATE') AND ( z_id_status = x_id_status ) THEN
  o_error  := 60044;
  x_msg    := 'The status you specify does not differ from the current status of the record';
  x_note   := 'No change in the status of the record was made';
  o_res    := xm.f_return_code(o_error, x_id_row,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if (x_mode = 'UPDATE') AND ( x_id_status <= 0 ) THEN
  o_error  := 60041;
  x_msg    := 'The status you specify is not correct';
  x_note   := 'No change in the status of the record was made';
  o_res    := xm.f_return_code(o_error, x_id_row,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------


  


/* ====================================================================================================================================================== */

if x_mode = 'INSERT' then ---- Разрешается вставлять сразу заблокированное разрешение ----

  INSERT INTO xm.k_permissions_wms ( id_status, id_invoker, id_person, id_location, id_permission )
  VALUES ( x_id_status, i_invoker, x_id_person, x_id_location, x_id_permission )
  RETURNING id_row into x_id_row;

end if;

/* ====================================================================================================================================================== */

if (x_mode = 'UPDATE') THEN

   UPDATE xm.k_permissions_wms SET id_status = x_id_status WHERE id_row > 0 AND id_row = x_id_row;

end if;

/* ====================================================================================================================================================== */

call xm.p_permission_wms_select_inner
(
    ---- Стандартные параметры
    o_list        := x_pak,
    o_res         := o_res,
    o_error       := o_error,
    v_info        := v_info,
    i_invoker     := i_invoker,
    i_lang        := i_lang,
    v_lang        := v_lang,
    v_key         := v_key,
    v_req         := v_req,
    v_code        := v_code,

    ---- Специфичные параметры
    vi_row        := x_id_row,
    vi_person     := 0,
    vi_location   := 0,
    vi_permission := 0,

    ---- Стандартные параметры
    vi_count      := 0,
    vi_limit      := 0,
    vi_offset     := 0
);


o_res  := xm.f_return_code(o_error, x_id_row,  0,x_msg, x_note, v_req, x_pak, x_com);

o_res  := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, vx_entity);

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person    => i_invoker,
  v_id_lang      => 0,
  v_id_msg       => o_error,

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
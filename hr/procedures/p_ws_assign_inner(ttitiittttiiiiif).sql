CREATE PROCEDURE hr.p_ws_assign_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_work_shift integer, IN vi_person integer, IN vi_hr_cat integer, IN vi_unit integer, IN vi_position integer, IN vb_delete boolean)
    LANGUAGE plpgsql
    AS $$    ---- Назначить (удалить) рабочую смену для персоны (или группы персон) ----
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
 x_proc        TEXT     := 'hr.p_ws_assign_inner';     b_access boolean := false;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_code_operation TEXT := i_invoker::TEXT || '-' || fx.random_code(8);

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=
  
  ro.is_hr_chief(i_invoker)              OR
  ro.is_sec_admin(i_invoker)             OR
  ro.is_hr_registrar(i_invoker)          OR
  ro.is_deputy (i_invoker)               OR
  ro.is_hr_report_attendance(i_invoker)  OR
  ro.is_hr_manager(i_invoker, vi_person) OR 
  ro.is_hr_spectator(i_invoker);


IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to assign a work shift to a person';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;










DELETE FROM hr.t_user_select WHERE (code_operation = x_code_operation) OR (time_operation + INTERVAL '5 minute' < d_current);

IF vi_person > 0 THEN
  vi_hr_cat    := 0;
  vi_position  := 0;
  vi_unit      := 0;
END IF;


INSERT INTO hr.ws_person (id_person)  ---- Заполним таблицу  hr.ws_person если там до сих пор нет данных о некоторых пользователях ----
  SELECT a.id_person
    FROM xm.h_person a
      LEFT JOIN hr.ws_person b ON a.id_person = b.id_person
        WHERE a.id_person > 0 AND b.id_person IS NULL;


INSERT INTO hr.t_user_select (code_operation, id_person)
SELECT x_code_operation, id_person
FROM
  xm.h_person a
    INNER JOIN
    xc.v_unit_s2 b ON a.id_unit = b.id_object
WHERE
  (id_person = vi_person OR vi_person < 1)
  AND
  (xm.f_where_parent_object(b.line_parent, vi_unit, a.id_unit))
  AND
  xm.f_where(a.id_staff, vi_hr_cat)
  AND
  xm.f_where(a.id_pos, vi_position);


IF vb_delete THEN  vi_work_shift = 0;  END IF;



UPDATE hr.ws_person ---- TODO: Переделать на UPDATE INNER JOIN ----
SET    id_work_shift = vi_work_shift
WHERE  ws_person.id_person IN (SELECT t_user_select.id_person FROM hr.t_user_select WHERE code_operation = x_code_operation);


x_pak := json_agg(query1)
FROM
(
  select ---- Выборка списка пользователей INNER JOIN назначенные пользователям рабочие смены ----
    
    p1.*,
    
    ws2.id_work_shift                    as "IdWorkShift",
    ws2.f_code                           as "CodeWorkShift",
    
    ws2.f_rank                           as "RankWorkShift",
    COALESCE(ws3.f_name, x_empty)        as "NameWorkShift"
  
  from xm.rs_person_v1(i_lang) p1
    
  INNER JOIN  ( SELECT id_person FROM hr.t_user_select WHERE code_operation = x_code_operation ) t1 ON p1."IdPerson" = t1.id_person
  INNER JOIN  hr.ws_person ws1               ON p1."IdPerson"      = ws1.id_person
  INNER JOIN  hr.ws_main   ws2    ON ws1.id_work_shift  = ws2.id_work_shift    
  LEFT JOIN   (select * from hr.ws_main_txt where id_lang = i_lang) ws3 ON ws1.id_work_shift = ws3.id_work_shift           
             
  ORDER BY p1."UserRank"
) query1;


DELETE FROM hr.t_user_select WHERE (code_operation = x_code_operation) OR (time_operation + INTERVAL '5 minute' < d_current);

x_pak := fx.check_collection_is_not_null(x_pak);

if x_pak = cx.empty_json_collection() THEN
  x_msg := 'No data found';
ELSE
  x_msg := 'Data provided in response to your request';
end if;

o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_empty, x_com);
o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, o_error, 'List of person work shifts');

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
CREATE PROCEDURE hr.q_latecomers(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Список опоздавших сотрудников ----

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'hr.q_latecomers'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_date          DATE    := d_current::DATE;

 x_deleted       INTEGER := fn.status_deleted();
 z_access        BOOLEAN := FALSE;

 z_count         INTEGER := 0;
 z_id_unit       INTEGER := 0;
 z_id_cat        INTEGER := 0;
 z_id_pos        INTEGER := 0;
 z_id_user       INTEGER := 0;
 z_unit_level    INTEGER := 0;

 z_person_fn     TEXT := '';
 z_person_sn     TEXT := '';

 z_offset        INTEGER  := 0;
 z_limit         INTEGER  := 1000000;

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

call xm.p_get_limit_and_offset(  v_req := v_req,  v_limit_default := 1000,  o_limit := z_limit,  o_offset := z_offset,  o_count_only := z_count  );

if (z_access = false) then z_access := ro.is_admin_or_deputy          (i_invoker);   END IF;
if (z_access = false) then z_access := ro.is_sec_admin                (i_invoker);   END IF;
if (z_access = false) then z_access := ro.is_hr_chief                 (i_invoker);   END IF;
if (z_access = false) then z_access := ro.is_hr_registrar             (i_invoker);   END IF;
if (z_access = false) then z_access := ro.is_hr_spectator             (i_invoker);   END IF;
if (z_access = false) then z_access := ro.is_hr_report_attendance     (i_invoker);   END IF;

IF z_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to receive data about persons';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


z_id_user      := xm.f_json_get_id_person(v_req);

x_date         := xm.f_json_date    ('Date', CURRENT_DATE, v_req);

z_id_unit      := xm.f_json_nn_int4 ('IdUnit',        v_req);
z_id_cat       := xm.f_json_nn_int4 ('IdCategory',    v_req);
z_id_pos       := xm.f_json_nn_int4 ('IdPosition',    v_req);

z_person_sn    := xm.f_json_text    ('SurName',       v_req);
z_person_fn    := xm.f_json_text    ('FirstName',     v_req);

x_pak := json_agg(query1) FROM ---- Это не агрегированные данные: по каждому сотруднику отдельная строка ----
(
  SELECT

    a.*,

    fx.date_to_string_seconds (f.d_first_enter) as "FirstEnter",

    fx.date_to_string_seconds (f.d_last_enter)  as "LastEnter",

    fx.date_to_string_seconds (f.d_last_exit)   as "LastExit",

    COALESCE(f.f_enter, 0)              AS "CountEnter",

    COALESCE(f.f_exit, 0)               AS "CountExit",

    COALESCE(f.location_at_work, 0)     AS "LocationAtWork",   ---- На работе ли сотрудник ----

    SIGN(COALESCE( f.id_row, 0))        as "IsRegistered",     ---- Была ли регистрация в этот день ----

    COALESCE( h."IdAbsence",   -1 )     as "IdAbsence",        ---- Имеется ли причина для опоздания ----

    COALESCE( h."DateStart",   '' )     as "DateStart",

    COALESCE( h."DateEnd",     '' )     as "DateEnd",

    COALESCE( h."NameAbsence", '' )     as "NameAbsence"

  FROM

      xm.rs_person_v1(i_lang, z_id_user) a

      INNER JOIN hr.f_latecomers(x_date) d         ON   a."IdPerson" = d.id_person

      LEFT JOIN hr.f_view_attendance(x_date) f     ON   a."IdPerson" = f.id_person

      LEFT JOIN hr.rs_person_absence (d_current, i_lang) h   ON   a."IdPerson" = h."IdPerson"

  WHERE

    xm.f_where_parent_object(a."PathUnit",      z_id_unit, a."IdUnit")
    AND
    xm.f_where( a."IdCategory",     z_id_cat)
    AND
    xm.f_where( a."IdPosition",     z_id_pos)
    AND
    xm.f_where_like( a."SurName",   z_person_sn)
    AND
    xm.f_where_like( a."FirstName", z_person_fn)
    AND 
    a."IdStatus" != x_deleted
 
  ORDER BY a."UserRank"  LIMIT z_limit OFFSET z_offset

) query1;


x_pak := fx.check_collection_is_not_null(x_pak);

IF z_count > 0 THEN

  z_count   	:= 	JSON_ARRAY_LENGTH(x_pak::JSON);
  x_msg       := 	z_count::TEXT;
  x_pak      := 	cx.empty_json_collection(); 
  o_res       := 	xm.f_return_code(0, z_count, 0, x_msg, x_note, v_req, x_pak, x_com);

RETURN; END IF;


o_res    := xm.f_return_code     (0, 0, x_msg, x_note, v_req, x_pak, x_com);
o_res    := xm.f_return_code_add (o_res, x_pak, 1, 1, o_error, 'List of latecomers', 'List of latecomers' );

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
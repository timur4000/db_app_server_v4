CREATE PROCEDURE hr.q_presence_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN v_date date, IN vi_user integer, IN vi_unit integer, IN vi_cat integer, IN vi_pos integer, IN vi_sex integer, IN vi_count integer, IN vi_limit integer, IN vi_offset integer)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Процедура подсчитывает список не пришедших на работу ----  

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'hr.q_presence_inner'; b_access BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_deleted        INTEGER := fn.status_deleted();
 vx_person_fn     TEXT := '';
 vx_person_sn     TEXT := '';

 x_time          TIMESTAMP := v_date; 
  
 z_count         INTEGER   := 0;
 z_offset        INTEGER   := 0;
 z_limit         INTEGER   := 1000000;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

call xm.p_get_limit_and_offset(  v_req := v_req,  v_limit_default := 1000,  o_limit := z_limit,  o_offset := z_offset,  o_count_only := z_count  );

if (b_access = false) then b_access := ro.is_deputy                   (i_invoker);   END IF;
if (b_access = false) then b_access := ro.is_sec_admin                (i_invoker);   END IF;
if (b_access = false) then b_access := ro.is_hr_chief                 (i_invoker);   END IF;
if (b_access = false) then b_access := ro.is_hr_registrar             (i_invoker);   END IF;
if (b_access = false) then b_access := ro.is_hr_spectator             (i_invoker);   END IF;
if (b_access = false) then b_access := ro.is_hr_report_attendance     (i_invoker);   END IF;

IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to receive data about persons';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF v_date = CURRENT_DATE THEN
   x_time := d_current;
END IF;

o_list := json_agg(query1) FROM ---- Это не агрегированные данные: по каждому сотруднику отдельная строка ----
(

  SELECT

    a.*,

    v_date AS "DateEvent",

    fx.datetime_to_string( b.d_first_enter ) AS "FirstEnter",

    fx.datetime_to_string( b.d_last_enter )  AS "LastEnter",

    fx.datetime_to_string( b.d_last_exit )   AS "LastExit",

    COALESCE(b.location_at_work, 0)                  AS "LocationAtWork",

    COALESCE(b.f_enter, 0)                           AS "CountEnter",

    COALESCE(b.f_exit, 0)                            AS "CountExit",

    TO_CHAR( ( COALESCE(b.time_at_work, 0)::TEXT || ' second')::INTERVAL, 'HH24:MI') AS "TimeAtWork",

    ---- COALESCE ( f."IdAbsence",    0)   as "IdAbsence", ---- Это уже есть в a.* ----

    COALESCE ( f."NameAbsence", '')   AS "NameAbsence",

    COALESCE ( f."DateStart",   '')   AS "AbsenceStart",

    COALESCE ( f."DateEnd",     '')   AS "AbsenceEnd"

  FROM

    xm.rs_person_v1(i_lang) a

      LEFT JOIN hr.f_view_attendance(v_date) b    ON a."IdPerson" = b.id_person

      LEFT JOIN hr.rs_person_absence(x_time, i_lang) f            ON a."IdPerson" = f."IdPerson"

  WHERE

    a."IdPerson" > 0
    AND
    a."FlagHr" > 0
    AND
    xm.f_where_parent_object(a."LineUnit", vi_unit, a."IdUnit")
    AND
    xm.f_where( a."IdCategory", vi_cat)
    AND
    xm.f_where( a."IdPosition", vi_pos)
    AND
    xm.f_where( a."IdGender", vi_sex)
    AND
    xm.f_where( a."IdPerson",    vi_user)
    AND
    xm.f_where_like( a."SurName", vx_person_sn)
    AND
    xm.f_where_like( a."FirstName", vx_person_fn)
    AND
    a."IdStatus" != x_deleted

  ORDER BY a."UserRank"  LIMIT z_limit OFFSET z_offset

) query1;


o_list := fx.check_collection_is_not_null(o_list);

IF vi_count > 0 THEN

  vi_count   	:= 	JSON_ARRAY_LENGTH(o_list::JSON);
  x_msg       := 	vi_count::TEXT;
  o_list      := 	cx.empty_json_collection();
  o_res       := 	xm.f_return_code(0, vi_count, 0, x_msg, x_note, v_req, x_pak, x_com);

RETURN; END IF;

o_res   := xm.f_return_code     (0, 0, x_msg, x_note, v_req, x_pak, x_com);
o_res   := xm.f_return_code_add (o_res, o_list, 1, 1, o_error, 'List of persons who have come to the work', 'List of persons who have come to the work' );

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
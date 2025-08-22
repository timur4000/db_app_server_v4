CREATE PROCEDURE hr.q_antenna_spotted_rfid_tag_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN v_code_antenna integer, IN v_time_msec bigint, IN v_rfid_tag text, IN v_id_device text, IN v_recursive_call boolean)
    LANGUAGE plpgsql
    AS $$   
 
DECLARE  ---------- Процедура предназначена для запуска из приложения SERVER ATTENDANCE ----------               

    x_msg	               TEXT := '';
    x_exc		             TEXT := '';
    x_note		           TEXT := '';
    x_table	             TEXT := '';
    x_state              TEXT := '';
		x_com                TEXT := '';		
		x_pak                TEXT := '';
    x_proc		           TEXT          := 'hr.q_antenna_spotted_rfid_tag_inner';
    d_date               DATE          := CURRENT_DATE;
    d_max_date           TIMESTAMP(3)  := CURRENT_DATE; ---- Наибольшая дата имеющаяся в таблице на сегодняшний день до вставки новой строки ----
    d_current            TIMESTAMP(3)  := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

    x_id_employee        INT4          := 0;
		x_id_unit            INT4          := 0;
    x_id_status          INT4          := 0;
    x_id_category        INT4          := 0;
    x_id_antenna         INT4          := 0;
	  x_id_pos             INT4          := 0;
    x_id_event           INT8          := 0;

    b_access             boolean := FALSE;

    x_empty              TEXT    := '';
    x_status_name        TEXT    := 'active';
    b_save_data          boolean := FALSE;

    x_diff_sec           INTEGER := 0;
    x_compensation_sec   INTEGER := 0;
    x_current_epoch_ms   BIGINT  := 0;      ---- Кол-во милли-секунд прошедших с 1970.01.01 по d_current ----

    x_new_id_row         BIGINT  := 0;
    x_prev_id_row        BIGINT  := 0;
    x_prev_time          TIMESTAMP(3);
    x_prev_action        INTEGER;

    x_trillion           BIGINT  := 1000000000000;  ---- Поправочный коэффициент, который помогает в том случае если время RFID READER настроено неправильно ----
    x_work               INTEGER;                   ---- Кол-во секунд проведённых на рабочем месте ----
    x_work_corrected     INTEGER;                   ---- Кол-во секунд проведённых на рабочем месте с учётом того, что засчитывается только штатное рабочее время ----
    x_location_at_work   INTEGER := 0;
    x_id_file_of_photo   BIGINT  := 0;
    x_len_file_of_photo  INTEGER := 0;
    x_temp               TEXT    := '';

    ts_exit              TIMESTAMP(3);
    ts_enter             TIMESTAMP(3);

    x_exit               TEXT;
    x_enter              TEXT;

    x_person_names       JSONB;
		x_person_full_name   JSONB;
	
		x_person_sn          TEXT;
		x_person_fn          TEXT;
		x_person_pn          TEXT;

    x_id_row             BIGINT  := 0;
    z_exit               INTEGER := 0;   
    x_is_exit            INTEGER := 0;
    x_count_employees    INTEGER := 0;

    x_hardware_code_antenna_incoming      INTEGER := xn.int4_sys_antenna_code_incoming();
    x_hardware_code_antenna_outgoing      INTEGER := xn.int4_sys_antenna_code_outgoing();
    x_time_current                        TEXT    := fx.date_to_string_seconds(d_current);                                             

BEGIN  /* Регистрация факта попадания персональной RFID-метки (принадлежащей сотруднику организации) в зону действия антенны прибора RFID READER */

/*===============================================================================================================================================================*/

  CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

  b_access := ro.is_hr_registrar (i_invoker) OR ro.is_admin_or_deputy(i_invoker); 

/*===============================================================================================================================================================*/
    
    ---- Перед использованием постарайтесь настроить правильное время для прибора RFID READER ----        

    if (b_access = false) AND (v_recursive_call = FALSE) THEN
        x_msg    := 'You do not have permission to record the arrival and departure of people';
        o_error  := 60009;
        o_res    := xm.f_return_code(o_error, 0, x_msg, x_note, v_rfid_tag, x_pak, x_com);
    return; end if;


    if v_rfid_tag ILIKE 'TEST%' THEN ---- Это тестовый запрос ----
        x_msg    := 'A test request from the client was received and processed by a stored procedure on the database server';
				x_note   := v_rfid_tag;
        o_error  := 0;
        o_res    := xm.f_return_code(o_error, 0, x_msg, x_note, v_rfid_tag, x_pak, x_com);
    return; end if;


    SELECT id_person,       id_status,       x_empty,     x_empty,     x_empty,    id_unit,       id_staff,   id_pos 
    INTO   x_id_employee, x_id_status,   x_person_fn, x_person_sn, x_person_pn,  x_id_unit,  x_id_category, x_id_pos
    FROM   xm.h_person  
    WHERE  f_rfid = v_rfid_tag AND f_rfid != x_empty AND id_person > 0;

    x_id_employee := COALESCE(x_id_employee, 0);

    if (x_id_employee <= 0)  then
        x_msg    := 'Person is not found';
        x_note   := 'Unknown RFID tag';
				x_com    := 'Unknown RFID tag';
        o_error  := 60053;
        o_res    := xm.f_return_code(o_error, 0, x_msg, x_note, v_rfid_tag, x_pak, x_com);
    return; END IF;


    ---- call p_debug( 1000, 'test RFID', v_rfid_tag, x_id_employee);


    if (x_id_status = fn.status_locked()) then
        x_status_name := 'locked';
    end if;

    if (x_id_status = fn.status_deleted()) then
        x_status_name := 'deleted';
    END IF;


    ---- v_code_antenna - это код антенны на устройстве RFID READER - То есть это данные, которые пришли от HARDWARE ----

    IF v_code_antenna = x_hardware_code_antenna_outgoing then
        x_id_antenna       := 2; ---- идентификатор действия "выбытие" из справочника c_antenna ----
        x_location_at_work := 0;
    else
        x_id_antenna       := 1; ---- идентификатор действия "прибытие" из справочника c_antenna  ----
        x_location_at_work := 1;
    END IF;

    x_is_exit              := 1 - x_location_at_work;

    /* ============================================================================================================================ */

    /* 
    Отмечать действие нужно только тогда, когда последняя запись (ЗА ТЕКУЩУЮ ДАТУ) 
    для данного пользователя содержала другое действие, не равное текущему
    или когда эта запись первая за текущую дату 
    */
  
    b_save_data :=
    COALESCE( (select max(id_row) from hr.f_view_antenna(d_date, x_id_employee) where id_antenna  = x_id_antenna), -2)
    <
    COALESCE( (select max(id_row) from hr.f_view_antenna(d_date, x_id_employee) where id_antenna != x_id_antenna), -1);


    IF b_save_data  THEN 

        IF
        EXISTS ---- Если существует запись о том же самом сотруднике, сделанная менее 1 секунды назад, то ничего записывать не будем ----
        (
        SELECT * FROM hr.f_view_antenna(d_date, x_id_employee) WHERE d_row  > ( d_current - INTERVAL '1 second' )
        )
        THEN
              b_save_data := FALSE;
              x_msg := 'This person has been registered less than 1 second ago';
        END IF;

    ELSE
        ---- Данное действие для данной персоны уже было зарегистрировано ----
        ---- Если зарегистрирован приход, тогда до тех пор, пока не будет зарегистрирован уход, повторный приход зарегистрирован не будет ----
        x_msg := 'This person has been already registered';

    END IF;


    /* ============================================================================================================================ */

    IF b_save_data THEN

        SELECT ---- Находим предыдущую строку (за сегодняшний день), относящуюся к данному сотруднику ----
               id_row,         d_row,       id_antenna,     time_at_work,    time_corrected
        INTO
               x_prev_id_row,  x_prev_time, x_prev_action,  x_work,          x_work_corrected
        FROM 
               hr.f_view_antenna(d_date, x_id_employee)
        WHERE 
               id_row = ( select max(id_row) from hr.f_view_antenna(d_date, x_id_employee) );


        x_prev_id_row := COALESCE( x_prev_id_row, 0);

        IF x_prev_action = x_id_antenna THEN  
              b_save_data := FALSE;  ---- Ошибка ! Предыдущая строка содержит то же самое действие антенны (приход/уход) ----
        END IF;
      
    END IF;

    /* ============================================================================================================================ */
















    /* ---- НАЧАЛО: Блок компенсации временной задержки регистрации сотрудника ---- */


    IF v_time_msec > x_trillion AND b_save_data AND xn.bool_hr_use_rfid_reader_timer_for_lag_compensation() THEN

       ---- Вычисляем "эпоху" в миллисекундах для текущего времени ----
       x_current_epoch_ms := ( EXTRACT( EPOCH FROM (d_current)::timestamp with time zone ) ) * 1000;
 
       ---- Вычисляем минимальную разницу в секундах для сегодняшней даты по всем записям ----
       SELECT  MIN(diff_sec) INTO x_compensation_sec  FROM hr.k_reader_time WHERE d_row = d_date;
        
       ---- Минимальная разница за сегодня на текущий момент ----
       x_compensation_sec := COALESCE( x_compensation_sec, 0 ); 

       /*
       Разница в секундах (между показаниями RFID READER и таблицей в БД) для текущей записи и плюс коэффициент 1 000 000 000. 
      
       x_diff_sec :=  FLOOR ( ABS( x_trillion + x_current_epoch_ms - v_time_msec ) / 1000 );
            
       Поправочный коэффициент  x_trillion  нужен для того чтобы результат всегда был положительным даже если не применять функцию abs.

       Это нужно в том случае, если время RFID READER настроено неправильно и может опережать время сервера баз данных. 
       По логике, отметка времени RFID READER всегда должна быть более ранней чем отметка времени сервера БД. Но так как эта логика 
       может быть нарушена вследствие неточной настройки времени прибора то приходится придумывать методы исправления такого недостатка.
       */

       x_diff_sec :=  FLOOR ( ABS( x_trillion + x_current_epoch_ms - v_time_msec ) / 1000 );

      
       IF (x_compensation_sec > 0) THEN

         x_compensation_sec := x_diff_sec - x_compensation_sec;
 
         ---- Вычисленную компенсацию уменьшим на 2 секунды, так как иногда бывает неточный подсчёт за счёт дробной части времени epoch ----
         ---- Время отметки сотрудников, у которых задержка составляет не более 2 секунд, не будет изменено ----

         x_compensation_sec := x_compensation_sec - 2;
         
         IF (x_compensation_sec < 0) THEN
  
          x_compensation_sec := 0;
  
         END IF;

       END IF;






       ----IF ( SELECT COUNT(*) FROM k_reader_time WHERE d_row = d_date ) < 1 THEN  ---- В день не более 1 строк запишем ----

       IF NOT EXISTS( SELECT * FROM hr.k_reader_time WHERE d_row = d_date ) THEN

           INSERT INTO hr.k_reader_time 
    
            ( d_row,     epoch_antenna_msec,    epoch_server_msec,      diff_sec,     compensation_sec   )
    
            VALUES 
    
            ( d_date,    v_time_msec,           x_current_epoch_ms,   x_diff_sec,     x_compensation_sec );
    
       END IF;





       x_note := fx.date_to_string_seconds(d_current);  


       
       ---- В этом блоке происходит компенсация задержки времени отметки о посещаемости ----
       IF ( x_compensation_sec > 0 ) THEN    


            ---- Вычислим наибольшую дату регистрации для данного сотрудника ----
      
            SELECT MAX(d_row) INTO d_max_date FROM hr.f_view_antenna(d_date, x_id_employee);
             
            d_max_date := COALESCE( d_max_date, d_date );
      
            d_max_date := d_max_date + INTERVAL '1 second'; ---- Найденное значение увеличим на 1 секунду ----
             
      
    

            /* =========== Самое главное - это изменение важнейшей переменной d_current =========== */

            d_current := d_current - ( ( INTERVAL '1 second' ) * x_compensation_sec );
    

            IF d_current < d_max_date THEN 
              ---- Скомпенсированное время не может быть более ранним чем наибольшая дата регистрации для данного сотрудника ----
              d_current := d_max_date;  
    
            END IF;


            IF d_current > CURRENT_TIMESTAMP THEN ---- Если вдруг не получилось нормально вычислить компенсацию то отменим компенсацию ----

                  d_current := CURRENT_TIMESTAMP;
                  x_compensation_sec := 0;

            END IF;

            /* ==================================================================================== */


       END IF;







       ---- x_time_current := xm.f_date_to_string_seconds(d_current);    

       ---- Этот блок только для отладки приложения ----

       /* ************************************ DEBUG ************************************ */
      

       ----x_note := ' --- ' || v_code_antenna::TEXT || ' --- ' || v_rfid_tag || ' --- ' || x_note || ' ----> ' || f_date_to_string_seconds(d_current);  
       
       ----x_temp := CASE WHEN x_compensation_sec = 0 THEN '' ELSE 'lag compensation' END;
       
       ----CALL p_debug(x_id_employee, x_temp, x_note, x_compensation_sec);

    
       /* ************************************ DEBUG ************************************ */

    END IF;


    /* ---- КОНЕЦ:  Блок компенсации временной задержки регистрации сотрудника ---- */




 
    x_work           := COALESCE(x_work,           0); 
    x_work_corrected := COALESCE(x_work_corrected, 0);

    if b_save_data then

        IF ( x_prev_id_row = 0 ) then ---- на сегодня это первая строка для данного пользователя ----
            
            x_work           := 0;
            x_work_corrected := 0;
            x_prev_time      := d_date;
        
        else

            if v_code_antenna = x_hardware_code_antenna_outgoing then ---- Если сейчас сигнал "выход" то делаем расчёт времени ----

               -------- Рабочее время засчитывается только при выходе сотрудника с работы.
               -------- За данный день рабочее время считается как количество секунд с НАКОПЛЕНИЕМ (нарастанием),
               -------- то есть значение имеет только последнее число за данный рабочий день.
                
               x_work := x_work + ABS(EXTRACT(EPOCH FROM (d_current - x_prev_time))); ---- Фактическое время (в секундах) на территории ----


              /*
              
              Здесь нужно вычислить, пересекается ли интервал  [ d_row_prev ; d_row ] с интервалом [ 09:00 ; 13:00 ] и с интервалом [ 14:00 ; 18:00 ]
              и если пересекается, то нужно вычислить длину пересечения (в секундах) с ОБОИМИ интервалами и записать эту длину в time_corrected. 
              Почему нужно вычислять длину пересечения именно с обоими интервалами ?
              Потому что интервал  [ d_row_prev ; d_row ] может иметь непустое пересечение сразу с обоими интервалами, а не только с одним.
                    
              */

               ---- TODO: Нужно написать функцию, которая для каждой персоны вычисляет именно её рабочее время. А пока это отключено ----
               x_work_corrected := x_work;

            end if;

        end if;

    END IF;





    ---- Если это самая первая строка за этот день для сотрудника и при этом это антенна ВХОД
    ---- то это непорядок, потому что первая антенная для сотрудника должна быть ВЫХОД
    ---- Поэтому следует сначала отметить ВЫХОД

    IF ( b_save_data ) AND ( v_recursive_call = FALSE ) AND ( x_prev_id_row = 0 ) AND ( x_id_antenna = 1 ) THEN

      call hr.q_antenna_spotted_rfid_tag_inner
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
        
          v_code_antenna   := x_hardware_code_antenna_outgoing,
          v_time_msec      := v_time_msec,
          v_rfid_tag       := v_rfid_tag,
          v_id_device      := v_id_device,
          v_recursive_call := TRUE   ---- <-----  !!! ----- 
          );

    END IF;

   










    if b_save_data then   /* =============================== Добавляем данные в таблицу k_antenna ( таблица фактов ) ===============================  */

        if v_code_antenna != x_hardware_code_antenna_outgoing then
            x_prev_time   := d_date;
        end if;
     
     
        insert into hr.k_antenna
            ( id_person,       id_antenna,   id_invoker,  time_at_work,  d_row,        d_row_prev,    id_row_prev ,   time_corrected   )
        VALUES
            ( x_id_employee, x_id_antenna, i_invoker,   x_work,  d_current, x_prev_time,   x_prev_id_row,  x_work_corrected )
        RETURNING id_row INTO x_new_id_row;     

        x_id_row := x_new_id_row;
      
    END IF;              /* =======================================================================================================================  */









    if b_save_data then ---- Заполним также таблицу с агрегированными данными ----

        if not exists(select * from hr.k_attendance where d_event = d_date and id_person = x_id_employee) then
            
            if v_code_antenna = x_hardware_code_antenna_incoming then ---- Отметим первый приход сотрудника ----
                insert into 
                    hr.k_attendance 
                    (id_person,    d_event, d_first_enter, d_last_enter, d_last_exit, id_antenna_last,  location_at_work, f_enter, f_exit  )
                    values 
                    (x_id_employee, d_date,  d_current,     d_current,    null,        x_id_antenna,     x_location_at_work , 1      , 0       );
            end if;
            
        else 
            
            if v_code_antenna = x_hardware_code_antenna_outgoing then ---- Отметим уход сотрудника ----
                
                z_exit := CASE WHEN ( x_prev_id_row = 0 ) THEN 0 ELSE 1 END;
                                
                update hr.k_attendance 
                  set 
                  d_last_exit      = d_current, 
                  time_at_work     = x_work, 
                  time_corrected   = x_work_corrected, 
                  id_antenna_last  = x_id_antenna, 
                  location_at_work = x_location_at_work,
                  f_exit           = f_exit + z_exit 
                WHERE 
                  d_event = d_date and id_person = x_id_employee; 

            else

                update hr.k_attendance                              ---- Отметим приход сотрудника ----
                    SET  
                     id_antenna_last  = x_id_antenna, 
										 d_last_enter     = d_current,
                     location_at_work = x_location_at_work,
                     f_enter          = f_enter + 1
                WHERE 
                     d_event = d_date and id_person = x_id_employee; 

            end IF;
            
        end if;

    END IF;
























  
  IF b_save_data THEN
   
      SELECT d_first_enter, d_last_exit 
      INTO   ts_enter,      ts_exit 
      FROM   hr.k_attendance 
      WHERE  d_event = d_date and id_person = x_id_employee; 
    
    
      x_exit   := COALESCE( fx.date_to_string_seconds(ts_exit) , x_empty);
      x_enter  := COALESCE( fx.date_to_string_seconds(ts_enter), x_empty);

      /* В этом запросе мы находим ID FILE фотографии персоны. Причём если файлов несколько, то отобран будет наиболее подходящий */
      SELECT id_file, f_length INTO x_id_file_of_photo, x_len_file_of_photo FROM xm.v_attachment_image_person_v1 WHERE id_object = x_id_employee ORDER BY file_priority, id_file DESC LIMIT 1;

      x_id_file_of_photo  := fn.not_null(x_id_file_of_photo);
      x_len_file_of_photo := fn.not_null(x_len_file_of_photo);     
         
      ---- Сколько сотрудников сейчас на работе ----
      SELECT COUNT(*) INTO x_count_employees FROM hr.k_attendance  WHERE  d_event = d_date AND location_at_work > 0;
        
 ELSE

      x_time_current := x_empty;

 END IF;




/*

x_note :=  

          'id_row='             || x_new_id_row::TEXT         || '; ' || ---- Идентификатор строки в таблице k_antenna ----
          'id_status='          || x_id_status::TEXT          || '; ' || ---- Идентификатор статуса сотрудника ----
          'id_file='            || x_id_file_of_photo::TEXT   || '; ' || ---- Идентификатор файла фотографии сотрудника ----
          'total_seconds='      || x_work::TEXT               || '; ' || ---- Сколько секунд проработал данный сотрудник ----
          'regular_seconds='    || x_work_corrected::TEXT     || '; ' || ---- Сколько секунд проработал данный сотрудник с учётом только штатного времени ----
          'time_registration='  || x_time_current             || '; ' || ---- Время регистрации (прихода или ухода) ----
          'time_first_enter='   || x_enter                    || '; ' || ---- Время первого прихода  ----
          'time_last_exit='     || x_exit                     || '; ' || ---- Время последнего ухода ---- 
          'count_employees='    || x_count_employees::TEXT    || '; ' || ---- Число сотрудников, находящихся на работе с учётом только что проведённой регистрации ----
          'name_status='        || x_status_name              || '; ' ;
*/


/* 
SELECT person_names INTO x_person_names     FROM xm.v_person_names_v1     WHERE id_person = x_id_employee;
SELECT full_name    INTO x_person_full_name FROM xm.v_person_full_name_v1 WHERE id_person = x_id_employee;

SELECT  x_person_names -> v_lang ->> 'Fn',  x_person_names -> v_lang ->> 'Pn',  x_person_names -> v_lang ->> 'Sn'
INTO                          x_person_fn,                        x_person_pn,                       x_person_sn;
*/


x_pak :=  json_agg(a)  from

(

	SELECT

  x_id_employee       as "IdUser",                     ---- Идентификатор пользователя ----

  x_id_employee       as "IdPerson",                   ---- Идентификатор пользователя ----
	
	v_rfid_tag          as "UserRfid",                   ---- Метка пользователя ----

	x_new_id_row        as "IdRow",                      ---- Идентификатор строки в таблице k_antenna ----
	
	x_id_antenna        as "IdAntennaDatabaseStandard",  ---- 1 = Вход; 2 = Выход;
	
	v_code_antenna      as "IdAntennaHardwareStandard",  ---- 1 = Вход; 0 = Выход;
  
  x_is_exit           as "IsExit",                     ---- 1 = Выход, 0 = Вход;
  
  (1 - x_is_exit)     as "IsEnter",
	
	v_time_msec         as "Milliseconds",               ---- Количество миллисекунд (данные из входного аргумента);
	
	v_id_device         as "IdDevice",                   ---- Идентификатор устройства RFID READER ----
	
/*
	x_person_fn         as "FirstName",
	
	x_person_sn         as "SurName",
	
	x_person_pn         as "Patronymic",
*/
	
  fx.ml_person_sn(x_id_employee)        as "MultilingualSurName",
	fx.ml_person_fn(x_id_employee)        as "MultilingualFirstName",
  fx.ml_person_pn(x_id_employee)        as "MultilingualPatronymic",
  fx.ml_person_full_name(x_id_employee) as "MultilingualPersonFullName",

	x_id_status         as "IdStatus",                 ---- Идентификатор статуса сотрудника ----
	
	x_id_unit           as "IdUnit",
	
	x_id_category       as "IdCategory",
	
	x_id_pos            as "IdPosition",

	x_id_file_of_photo  as "IdFile",                   ---- Идентификатор файла фотографии сотрудника ----
  
  x_len_file_of_photo as "LenFile",                  ---- Размер файла фотографии сотрудника в байтах ----

	x_work              as "TotalSeconds",             ---- Сколько секунд данный сотрудник был на территории ----

	x_work_corrected    as "RegularSeconds",           ---- Сколько секунд проработал данный сотрудник с учётом только штатного времени ----

	x_time_current      as "TimeRegistrationString",   ---- Время регистрации действия (прихода или ухода) ----

	x_enter             as "TimeFirstEnterString",     ---- Время первого прихода  (в виде строки)  ----

	x_exit              as "TimeLastExitString",       ---- Время последнего ухода (в виде строки)  ----

	x_count_employees   as "CountEmployees",           ---- Число сотрудников, находящихся на работе с учётом только что проведённой регистрации ----

	x_status_name       as "NameStatus",               ---- Код статуса на английском языке ----
	
  x_person_full_name  as "UserFullName",             ---- Полное имя пользователя в переменной типа JSONB (на всех языках) ----

  x_person_names      AS "UserNames"                 ---- Фамилия, Имя, Отчество пользователя в переменной типа JSONB (на всех языках) ----

) a;


x_pak := fx.check_collection_is_not_null(x_pak);

---- Если это рекурсивный вызов процедуры то записывать в таблицу k_registration ничего не будем ----

IF (v_recursive_call = FALSE) AND (x_new_id_row > 0) AND ( LENGTH(x_pak) > 5 ) THEN

  x_temp := TRIM( TRAILING ']' FROM TRIM( LEADING '[' FROM x_pak)); ---- Убрать квадратные скобки в начале и в конце строки ----

	INSERT INTO hr.k_registration 
	(id_row,       d_row,     id_person,        id_antenna,   rfid_tag,   result_json)
	VALUES
	(x_new_id_row, d_current, x_id_employee,  x_id_antenna, v_rfid_tag, x_temp);
	
	x_temp := x_empty;

END IF;


IF (v_recursive_call = FALSE)  AND  ( x_new_id_row > 0 )  AND  ( x_new_id_row % 10000 = 0 ) THEN

   ---- Удаление старых строк из таблицы hr.k_registration ----
   DELETE FROM hr.k_registration WHERE (d_row + (INTERVAL '7 DAY')) < d_current;
 
END IF;



o_res := xm.f_return_code(0, x_id_employee, 0, x_msg, x_note, v_rfid_tag, x_empty);
o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, '1', x_empty, 'Data on registration of entry or exit of a person', x_empty, x_empty);


-------------------------------------------------------------------------------------------------------------------------------------------------------------------------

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
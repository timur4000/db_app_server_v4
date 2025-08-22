CREATE FUNCTION hr.f_view_attendance(v_date date, v_id_person integer) RETURNS SETOF hr.k_attendance
    LANGUAGE sql
    AS $$
SELECT * FROM hr.k_attendance WHERE DATE(d_event) = v_date AND id_person = v_id_person;
$$;
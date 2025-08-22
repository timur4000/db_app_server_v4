CREATE FUNCTION hr.f_view_attendance(v_date date) RETURNS SETOF hr.k_attendance
    LANGUAGE sql
    AS $$
SELECT * FROM hr.k_attendance WHERE DATE(d_event) = v_date;
$$;
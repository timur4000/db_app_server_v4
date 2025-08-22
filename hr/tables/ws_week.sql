CREATE TABLE hr.ws_week (
    id_row integer NOT NULL,
    id_day integer NOT NULL,
    id_work_shift integer NOT NULL,
    is_enabled integer DEFAULT 0 NOT NULL,
    f_hour integer NOT NULL,
    f_minute integer NOT NULL,
    f_duration_minutes integer NOT NULL,
    CONSTRAINT ws_week_f_duration_minutes_check CHECK (((f_duration_minutes > '-1'::integer) AND (f_duration_minutes < 1441))),
    CONSTRAINT ws_week_f_hour_check CHECK (((f_hour > '-1'::integer) AND (f_hour < 24))),
    CONSTRAINT ws_week_f_minute_check CHECK (((f_minute > '-1'::integer) AND (f_minute < 60))),
    CONSTRAINT ws_week_id_day_check CHECK (((id_day > 0) AND (id_day < 8))),
    CONSTRAINT ws_week_is_enabled_check CHECK (((is_enabled > '-1'::integer) AND (is_enabled < 2)))
);
 
ALTER TABLE hr.ws_week ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME hr.ws_week_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY hr.ws_week
    ADD CONSTRAINT ws_week_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY hr.ws_week
    ADD CONSTRAINT ws_week_id_work_shift_fkey FOREIGN KEY (id_work_shift) REFERENCES hr.ws_main(id_work_shift) ON DELETE CASCADE;
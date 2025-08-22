CREATE TABLE hr.ws_main (
    id_work_shift integer NOT NULL,
    f_hour integer NOT NULL,
    f_minute integer NOT NULL,
    f_duration_minutes integer NOT NULL,
    f_rank integer DEFAULT 0 NOT NULL,
    f_code text NOT NULL,
    CONSTRAINT ws_main_f_duration_minutes_check CHECK (((f_duration_minutes > '-1'::integer) AND (f_duration_minutes < 1441))),
    CONSTRAINT ws_main_f_hour_check CHECK (((f_hour > '-1'::integer) AND (f_hour < 24))),
    CONSTRAINT ws_main_f_minute_check CHECK (((f_minute > '-1'::integer) AND (f_minute < 60)))
);
 
ALTER TABLE hr.ws_main ALTER COLUMN id_work_shift ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME hr.ws_main_id_work_shift_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY hr.ws_main
    ADD CONSTRAINT ws_main_code_object_key UNIQUE (f_code);
 
ALTER TABLE ONLY hr.ws_main
    ADD CONSTRAINT ws_main_pkey PRIMARY KEY (id_work_shift);
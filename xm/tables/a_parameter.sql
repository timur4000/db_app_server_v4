CREATE TABLE xm.a_parameter (
    id_type_parameter integer DEFAULT 0 NOT NULL,
    is_active integer DEFAULT 1 NOT NULL,
    is_hidden integer DEFAULT 0 NOT NULL,
    is_editable integer DEFAULT 0 NOT NULL,
    value_integer bigint NOT NULL,
    value_min bigint DEFAULT '-9223372036854775808'::bigint NOT NULL,
    value_max bigint DEFAULT '9223372036854775807'::bigint NOT NULL,
    id_parameter text NOT NULL,
    value_string text DEFAULT ''::text NOT NULL,
    f_main_group text DEFAULT 'Information system'::text NOT NULL,
    f_sub_group text DEFAULT 'General'::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL,
    f_rank text DEFAULT ''::text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL,
    f_func text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_parameter
    ADD CONSTRAINT a_parameter_pkey PRIMARY KEY (id_parameter);
 
ALTER TABLE ONLY xm.a_parameter
    ADD CONSTRAINT a_parameter_id_type_parameter_fkey FOREIGN KEY (id_type_parameter) REFERENCES xm.a_type_parameter(id_type_parameter);
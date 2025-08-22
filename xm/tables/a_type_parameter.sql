CREATE TABLE xm.a_type_parameter (
    id_type_parameter integer NOT NULL,
    n_type_parameter text NOT NULL,
    code_parameter text DEFAULT ''::text NOT NULL,
    note_parameter text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_type_parameter
    ADD CONSTRAINT a_type_parameter_pkey PRIMARY KEY (id_type_parameter);
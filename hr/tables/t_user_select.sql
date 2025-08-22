CREATE TABLE hr.t_user_select (
    id_person integer NOT NULL,
    code_operation text NOT NULL,
    time_operation timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);
 
ALTER TABLE ONLY hr.t_user_select
    ADD CONSTRAINT t_user_select_pkey PRIMARY KEY (id_person, code_operation);
 
ALTER TABLE ONLY hr.t_user_select
    ADD CONSTRAINT t_user_select_id_user_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person);
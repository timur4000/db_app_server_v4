CREATE TABLE hr.ws_person (
    id_work_shift integer DEFAULT 0 NOT NULL,
    id_person integer NOT NULL
);
 
ALTER TABLE ONLY hr.ws_person
    ADD CONSTRAINT ws_person_pkey PRIMARY KEY (id_person);
 
ALTER TABLE ONLY hr.ws_person
    ADD CONSTRAINT ws_person_id_person_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person) ON DELETE CASCADE;
 
ALTER TABLE ONLY hr.ws_person
    ADD CONSTRAINT ws_person_id_work_shift_fkey FOREIGN KEY (id_work_shift) REFERENCES hr.ws_main(id_work_shift) ON DELETE CASCADE;
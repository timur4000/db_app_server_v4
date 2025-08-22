CREATE TABLE xm.h_event_person_txt (
    id_row bigint NOT NULL,
    id_person_event integer,
    id_lang integer,
    person_sn text NOT NULL,
    person_fn text NOT NULL,
    person_pn text NOT NULL,
    f_login text NOT NULL
);
 
ALTER TABLE xm.h_event_person_txt ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.h_event_person_txt_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.h_event_person_txt
    ADD CONSTRAINT h_event_person_txt_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY xm.h_event_person_txt
    ADD CONSTRAINT uk_ml_person_name_for_event_log UNIQUE (id_person_event, id_lang);
 
CREATE INDEX index_h_event_person_txt_1 ON xm.h_event_person_txt USING btree (id_person_event);
 
CREATE INDEX index_h_event_person_txt_2 ON xm.h_event_person_txt USING btree (id_lang);
 
ALTER TABLE ONLY xm.h_event_person_txt
    ADD CONSTRAINT h_event_person_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object);
 
ALTER TABLE ONLY xm.h_event_person_txt
    ADD CONSTRAINT h_event_person_txt_id_person_event_fkey FOREIGN KEY (id_person_event) REFERENCES xm.h_event_person(id_person_event);
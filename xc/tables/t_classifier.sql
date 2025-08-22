CREATE TABLE xc.t_classifier (
    id_object integer NOT NULL,
    id_entity integer NOT NULL,
    id_lang integer NOT NULL,
    id_reg bigint DEFAULT 0 NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_short text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL,
    CONSTRAINT check_t_classifier_column_id_reg_must_be_positive_number CHECK ((id_reg > 0))
);
 
ALTER TABLE ONLY xc.t_classifier
    ADD CONSTRAINT pk_classifier_text PRIMARY KEY (id_object, id_entity, id_lang);
 
CREATE INDEX idx_t_classifier_entity ON xc.t_classifier USING btree (id_entity);
 
CREATE INDEX idx_t_classifier_lang ON xc.t_classifier USING btree (id_lang);
 
CREATE INDEX idx_t_classifier_object ON xc.t_classifier USING btree (id_object);
 
CREATE INDEX idx_t_classifier_reg ON xc.t_classifier USING btree (id_reg);
 
CREATE UNIQUE INDEX unique_index_for_table_text_classifier_id_reg_and_id_lang ON xc.t_classifier USING btree (id_lang, id_reg) WHERE (id_reg > 0);
 
ALTER TABLE ONLY xc.t_classifier
    ADD CONSTRAINT t_classifier_id_entity_fkey FOREIGN KEY (id_entity) REFERENCES xm.a_entity(id_entity);
 
ALTER TABLE ONLY xc.t_classifier
    ADD CONSTRAINT t_classifier_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object);
 
ALTER TABLE ONLY xc.t_classifier
    ADD CONSTRAINT t_classifier_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
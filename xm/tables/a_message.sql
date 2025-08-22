CREATE TABLE xm.a_message (
    id_msg integer NOT NULL,
    id_log_level integer DEFAULT 0 NOT NULL,
    f_group text DEFAULT 'unknown'::text NOT NULL,
    f_code text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_message
    ADD CONSTRAINT a_message_pkey PRIMARY KEY (id_msg);
 
CREATE TRIGGER trg_message_table_after_insert AFTER INSERT ON xm.a_message FOR EACH ROW EXECUTE FUNCTION xm.f_trigger_message_table_after_insert();
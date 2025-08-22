CREATE TABLE xm.a_request_handler (
    api_version text DEFAULT 'v4'::text NOT NULL,
    type_request text NOT NULL,
    stored_procedure text NOT NULL,
    f_group text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_request_handler
    ADD CONSTRAINT pk_a_request_handler PRIMARY KEY (api_version, type_request);
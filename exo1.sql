CREATE TABLE section (
    course_id VARCHAR(10),
    sec_id VARCHAR(10),
    semester VARCHAR(10),
    year INTEGER,
    building VARCHAR(10),
    room_number VARCHAR(10),
    time_slot_id VARCHAR(10),

    CHECK (semester IN ('Fall', 'Winter', 'Spring', 'Summer')),

    PRIMARY KEY (course_id, sec_id, semester, year)
);

INSERT INTO course (course_id, title, dept_name, credits) VALUES ('BIO-101', 'Intro. to Biology', 'Biology', 4);

CREATE TABLE positions (
    position_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(100),
    salary NUMERIC(12, 2) NOT NULL CHECK (salary >= 0)
);

CREATE TABLE employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name VARCHAR(100) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    position_id INTEGER NOT NULL,
    specialization VARCHAR(150),
    birth_date DATE,
    phone VARCHAR(20),
    residence_address TEXT,
    registration_address TEXT,
    photo TEXT,
    diploma_number VARCHAR(50),
    diploma_photo TEXT,
    passport_series VARCHAR(10),
    passport_number VARCHAR(20),

    CONSTRAINT fk_employee_position
        FOREIGN KEY (position_id)
        REFERENCES positions(position_id)
);

CREATE TABLE classrooms (
    classroom_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL,
    has_equipment BOOLEAN DEFAULT FALSE,
    floor INTEGER,
    seat_count INTEGER CHECK (seat_count >= 0),
    responsible_employee_id INTEGER,

    CONSTRAINT fk_classroom_employee
        FOREIGN KEY (responsible_employee_id)
        REFERENCES employees(employee_id)
);

CREATE TABLE subjects (
    subject_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    subject_name VARCHAR(150) NOT NULL,
    curriculum TEXT,
    teacher_id INTEGER NOT NULL,

    CONSTRAINT fk_subject_teacher
        FOREIGN KEY (teacher_id)
        REFERENCES employees(employee_id)
);

CREATE TABLE classes (
    class_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_number INTEGER NOT NULL CHECK (class_number BETWEEN 1 AND 11),
    class_letter CHAR(1) NOT NULL,
    class_teacher_id INTEGER NOT NULL,

    CONSTRAINT fk_class_teacher
        FOREIGN KEY (class_teacher_id)
        REFERENCES employees(employee_id),

    CONSTRAINT uq_class UNIQUE (class_number, class_letter)
);

CREATE TABLE students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    photo TEXT,
    last_name VARCHAR(100) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    gender VARCHAR(10),
    birth_date DATE,
    phone VARCHAR(20),
    registration_address TEXT,
    residence_address TEXT,
    passport_series VARCHAR(10),
    passport_number VARCHAR(20),
    birth_certificate VARCHAR(50),
    class_id INTEGER NOT NULL,

    CONSTRAINT fk_student_class
        FOREIGN KEY (class_id)
        REFERENCES classes(class_id),

    CONSTRAINT uq_student_passport
        UNIQUE (passport_series, passport_number)
);

CREATE TABLE parents (
    parent_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name VARCHAR(100) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    birth_date DATE,
    phone VARCHAR(20),
    education VARCHAR(150),
    workplace VARCHAR(200),
    registration_address TEXT,
    residence_address TEXT,
    passport TEXT
);

CREATE TABLE student_parents (
    student_id INTEGER NOT NULL,
    parent_id INTEGER NOT NULL,
    relationship VARCHAR(50),

    PRIMARY KEY (student_id, parent_id),

    CONSTRAINT fk_student_parent_student
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_student_parent_parent
        FOREIGN KEY (parent_id)
        REFERENCES parents(parent_id)
        ON DELETE CASCADE
);

CREATE TABLE lessons (
    lesson_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lesson_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    classroom_id INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    class_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,

    CONSTRAINT fk_lesson_classroom
        FOREIGN KEY (classroom_id)
        REFERENCES classrooms(classroom_id),

    CONSTRAINT fk_lesson_subject
        FOREIGN KEY (subject_id)
        REFERENCES subjects(subject_id),

    CONSTRAINT fk_lesson_class
        FOREIGN KEY (class_id)
        REFERENCES classes(class_id),

    CONSTRAINT fk_lesson_employee
        FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id),

    CONSTRAINT chk_lesson_time
        CHECK (end_time > start_time)
);

CREATE TABLE journal (
    journal_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lesson_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    attendance VARCHAR(30),
    grade NUMERIC(4, 2)
        CHECK (grade IS NULL OR (grade >= 0 AND grade <= 100)),
    comment TEXT,

    CONSTRAINT fk_journal_lesson
        FOREIGN KEY (lesson_id)
        REFERENCES lessons(lesson_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_journal_student
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_journal_student_lesson
        UNIQUE (lesson_id, student_id)
);
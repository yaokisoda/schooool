
BEGIN;

ALTER TABLE journal
ALTER COLUMN grade TYPE NUMERIC(5,2);

INSERT INTO positions(name,category,salary) VALUES
('Директор','Администрация',95000),
('Заместитель директора','Администрация',80000),
('Учитель математики','Педагогический состав',65000),
('Учитель русского языка','Педагогический состав',63000),
('Учитель литературы','Педагогический состав',62000),
('Учитель английского языка','Педагогический состав',64000),
('Учитель истории','Педагогический состав',61000),
('Учитель биологии','Педагогический состав',61000),
('Учитель физики','Педагогический состав',65000),
('Учитель информатики','Педагогический состав',66000),
('Учитель физкультуры','Педагогический состав',58000),
('Классный руководитель','Педагогический состав',60000);

INSERT INTO employees
(last_name,first_name,middle_name,position_id,specialization,phone,diploma_number,passport_series,passport_number)
VALUES
('Соколов','Андрей','Викторович',(SELECT position_id FROM positions WHERE name='Директор'),'Управление','+7-900-100-00-01','ДИП001','4501','100001'),
('Морозова','Елена','Павловна',(SELECT position_id FROM positions WHERE name='Заместитель директора'),'Организация учебного процесса','+7-900-100-00-02','ДИП002','4502','100002'),
('Иванова','Мария','Сергеевна',(SELECT position_id FROM positions WHERE name='Учитель математики'),'Математика','+7-900-100-00-03','ДИП003','4503','100003'),
('Петров','Дмитрий','Алексеевич',(SELECT position_id FROM positions WHERE name='Учитель русского языка'),'Русский язык','+7-900-100-00-04','ДИП004','4504','100004'),
('Смирнова','Ольга','Игоревна',(SELECT position_id FROM positions WHERE name='Учитель литературы'),'Литература','+7-900-100-00-05','ДИП005','4505','100005'),
('Кузнецов','Сергей','Михайлович',(SELECT position_id FROM positions WHERE name='Учитель английского языка'),'Английский язык','+7-900-100-00-06','ДИП006','4506','100006'),
('Попова','Анна','Владимировна',(SELECT position_id FROM positions WHERE name='Учитель истории'),'История','+7-900-100-00-07','ДИП007','4507','100007'),
('Васильев','Илья','Романович',(SELECT position_id FROM positions WHERE name='Учитель биологии'),'Биология','+7-900-100-00-08','ДИП008','4508','100008'),
('Фёдорова','Наталья','Олеговна',(SELECT position_id FROM positions WHERE name='Учитель физики'),'Физика','+7-900-100-00-09','ДИП009','4509','100009'),
('Николаев','Павел','Евгеньевич',(SELECT position_id FROM positions WHERE name='Учитель информатики'),'Информатика','+7-900-100-00-10','ДИП010','4510','100010'),
('Орлова','Татьяна','Борисовна',(SELECT position_id FROM positions WHERE name='Учитель физкультуры'),'Физическая культура','+7-900-100-00-11','ДИП011','4511','100011'),
('Волкова','Ирина','Андреевна',(SELECT position_id FROM positions WHERE name='Классный руководитель'),'Классное руководство','+7-900-100-00-12','ДИП012','4512','100012');

INSERT INTO classrooms
(room_number,has_equipment,floor,seat_count,responsible_employee_id)
SELECT x.room_no,true,x.fl,30,e.employee_id
FROM
(VALUES
('101',1,'Соколов','Андрей'),
('102',1,'Морозова','Елена'),
('201',2,'Иванова','Мария'),
('202',2,'Петров','Дмитрий'),
('203',2,'Николаев','Павел'),
('Спортзал',1,'Орлова','Татьяна')
) x(room_no,fl,ln,fn)
JOIN employees e
ON e.last_name=x.ln AND e.first_name=x.fn;

INSERT INTO subjects(subject_name,curriculum,teacher_id)
SELECT x.subj,'Учебная программа: основные темы и практические задания',e.employee_id
FROM
(VALUES
('Математика','Иванова','Мария'),
('Русский язык','Петров','Дмитрий'),
('Литература','Смирнова','Ольга'),
('Английский язык','Кузнецов','Сергей'),
('История','Попова','Анна'),
('Биология','Васильев','Илья'),
('Физика','Фёдорова','Наталья'),
('Информатика','Николаев','Павел'),
('Физическая культура','Орлова','Татьяна'),
('Обществознание','Морозова','Елена')
) x(subj,ln,fn)
JOIN employees e
ON e.last_name=x.ln AND e.first_name=x.fn;

INSERT INTO classes(class_number,class_letter,class_teacher_id)
SELECT 7,'А',employee_id
FROM employees WHERE last_name='Волкова';

INSERT INTO classes(class_number,class_letter,class_teacher_id)
SELECT 7,'Б',employee_id
FROM employees WHERE last_name='Морозова';

DO $$
DECLARE
  surnames text[] := ARRAY[
    'Александров','Борисова','Васильев','Громова','Данилов',
    'Егорова','Жуков','Зайцева','Ильин','Крылова',
    'Лебедев','Михайлова','Новиков','Осипова','Павлов',
    'Романов','Семёнова','Тихонов','Ульянова','Филиппов',
    'Харитонова','Цветков','Чернова','Шестаков','Щербакова',
    'Яковлев','Абрамова','Беляев','Виноградова','Гаврилов'
  ];

  names text[] := ARRAY[
    'Артём','Софья','Максим','Алиса','Егор',
    'Полина','Кирилл','Виктория','Матвей','Дарья',
    'Тимофей','Ева','Роман','Ксения','Даниил',
    'Марк','Арина','Никита','Милана','Глеб',
    'Вероника','Артём','Мария','Иван','Анастасия',
    'Лев','Екатерина','Денис','Алина','Степан'
  ];

  mids text[] := ARRAY[
    'Ильич','Денисовна','Олегович','Павловна','Сергеевич',
    'Андреевна','Романович','Игоревна','Алексеевич','Михайловна',
    'Владимирович','Олеговна','Дмитриевич','Ильинична','Евгеньевич',
    'Андреевич','Максимовна','Петрович','Сергеевна','Игоревич',
    'Романовна','Владиславович','Денисовна','Олегович','Павловна',
    'Сергеевич','Ильинична','Михайлович','Евгеньевна','Романович'
  ];

  parent_first text[] := ARRAY[
    'Илья','Марина','Олег','Павла','Сергей',
    'Анна','Роман','Ирина','Алексей','Елена',
    'Владимир','Ольга','Дмитрий','Наталья','Евгений',
    'Андрей','Мария','Пётр','Светлана','Игорь',
    'Роман','Владислав','Денис','Олег','Павел',
    'Сергей','Илья','Михаил','Евгений','Роман'
  ];

  i int;
  sid int;
  pid int;
  clid int;

BEGIN
  FOR i IN 1..30 LOOP

    SELECT class_id INTO clid
    FROM classes
    WHERE class_number=7
      AND class_letter=CASE WHEN i<=15 THEN 'А' ELSE 'Б' END;

    INSERT INTO students
    (last_name,first_name,middle_name,gender,birth_date,phone,
     registration_address,residence_address,birth_certificate,class_id)
    VALUES
    (
      surnames[i],
      names[i],
      mids[i],
      CASE WHEN i%2=0 THEN 'Ж' ELSE 'М' END,
      DATE '2012-01-01'+(i*9),
      '+7-903-'||LPAD(i::text,3,'0')||'-00-01',
      'г. Москва, ул. Учебная, д. '||i,
      'г. Москва, ул. Учебная, д. '||i,
      'VII-'||LPAD(i::text,6,'0'),
      clid
    )
    RETURNING student_id INTO sid;

    INSERT INTO parents
    (last_name,first_name,middle_name,birth_date,phone,education,
     workplace,registration_address,residence_address,passport)
    VALUES
    (
      surnames[i],
      parent_first[i],
      'Родитель '||i,
      DATE '1980-01-01'+(i*30),
      '+7-904-'||LPAD(i::text,3,'0')||'-00-02',
      'Высшее',
      'Организация №'||i,
      'г. Москва, ул. Семейная, д. '||i,
      'г. Москва, ул. Семейная, д. '||i,
      '45 20 '||LPAD((200000+i)::text,6,'0')
    )
    RETURNING parent_id INTO pid;

    INSERT INTO student_parents(student_id,parent_id,relationship)
    VALUES(sid,pid,CASE WHEN i%2=0 THEN 'мать' ELSE 'отец' END);

  END LOOP;
END $$;

INSERT INTO lessons
(lesson_date,start_time,end_time,classroom_id,
 subject_id,class_id,employee_id)
SELECT
  DATE '2026-09-01' + d.day_no,
  TIME '08:30' + (t.slot_no-1)*INTERVAL '1 hour 10 minutes',
  TIME '09:15' + (t.slot_no-1)*INTERVAL '1 hour 10 minutes',
  cr.classroom_id,
  s.subject_id,
  c.class_id,
  s.teacher_id
FROM classes c
CROSS JOIN generate_series(0,4) AS d(day_no)
CROSS JOIN generate_series(1,2) AS t(slot_no)
JOIN subjects s
ON s.subject_id = (
  SELECT subject_id
  FROM subjects
  ORDER BY subject_id
  OFFSET (
    (d.day_no*2+t.slot_no+
     CASE WHEN c.class_letter='Б' THEN 3 ELSE 0 END) % 10
  )
  LIMIT 1
)
JOIN classrooms cr
ON cr.room_number =
  CASE
    WHEN s.subject_name='Физическая культура' THEN 'Спортзал'
    WHEN s.subject_name='Информатика' THEN '203'
    WHEN s.subject_name IN ('Математика','Физика') THEN '201'
    ELSE '202'
  END;


INSERT INTO journal
(lesson_id,student_id,attendance,grade,comment)
SELECT
  l.lesson_id,
  s.student_id,
  CASE
    WHEN (l.lesson_id+s.student_id)%17=0 THEN 'Отсутствовал'
    ELSE 'Присутствовал'
  END,
  CASE
    WHEN (l.lesson_id+s.student_id)%17=0 THEN NULL
    ELSE (2+((l.lesson_id+s.student_id)%4))::NUMERIC(5,2)
  END,
  CASE
    WHEN (l.lesson_id+s.student_id)%17=0 THEN 'Отсутствие на занятии'
    ELSE 'Работа на уроке выполнена'
  END
FROM lessons l
JOIN students s ON s.class_id=l.class_id;


COMMIT;

/* Step Project SQL
2026-05-27
by MK */
-- 1. Покажіть середню зарплату співробітників за кожен рік, до 2005 року.
SELECT YEAR(from_date) AS year_date,
	ROUND(AVG(salary), 2) AS AvgSal
FROM employees.salaries
WHERE YEAR(from_date) < 2005
GROUP BY YEAR(from_date)
ORDER BY year_date;

/*2. Покажіть середню зарплату співробітників по кожному відділу.
Примітка: потрібно розрахувати по поточній зарплаті, та поточному відділу співробітників*/
SELECT dep.dept_name,
	ROUND(AVG(sal.salary), 2) AS AvgSal
FROM employees.salaries sal
INNER JOIN employees.dept_emp demp
	ON sal.emp_no = demp.emp_no
    AND demp.to_date > CURDATE()
INNER JOIN employees.departments dep
	ON demp.dept_no = dep.dept_no
WHERE sal.to_date > CURDATE()
GROUP BY dep.dept_name;

-- 3. Покажіть середню зарплату співробітників по кожному відділу за кожний рік
SELECT dep.dept_name,
	YEAR(sal.from_date) AS year_date,
	ROUND(AVG(sal.salary), 2) AS AvgSal
FROM employees.salaries sal
INNER JOIN employees.dept_emp demp
	ON sal.emp_no = demp.emp_no
    AND (sal.from_date BETWEEN demp.from_date AND demp.to_date
		OR sal.to_date BETWEEN demp.from_date AND demp.to_date)
INNER JOIN employees.departments dep
	ON demp.dept_no = dep.dept_no
GROUP BY dep.dept_name,
	year_date
ORDER BY dep.dept_name,
	year_date;

-- 4. Покажіть відділи в яких зараз працює більше 15000 співробітників.
SELECT dep.dept_name,
	COUNT(emp_no) AS EmpNum
FROM employees.dept_emp demp
INNER JOIN employees.departments dep
	ON demp.dept_no = dep.dept_no
WHERE demp.to_date > CURDATE()
GROUP BY dep.dept_name
HAVING COUNT(emp_no) > 15000;

-- 5. Для менеджера який працює найдовше покажіть його номер, відділ, дату прийому на роботу, прізвище

SELECT @max_long_work := MAX(TIMESTAMPDIFF (DAY, emp.hire_date, CURDATE()))
FROM employees.dept_manager dmng
INNER JOIN employees.employees emp
	ON dmng.emp_no = emp.emp_no
WHERE dmng.to_date > CURDATE();

SELECT dmng.emp_no,
	dep.dept_name,
    emp.hire_date,
	emp.last_name
FROM employees.employees emp
INNER JOIN employees.dept_manager dmng
	ON emp.emp_no = dmng.emp_no
	AND TIMESTAMPDIFF (DAY, emp.hire_date, CURDATE()) = @max_long_work
INNER JOIN employees.departments dep
	ON dmng.dept_no = dep.dept_no;
    
-- 6. Покажіть топ-10 діючих співробітників компанії з найбільшою різницею між їх зарплатою і середньою зарплатою в їх відділі.
WITH cte_avg_sal AS
(
	SELECT demp.dept_no,
		ROUND(AVG(sal.salary), 2) AS AvgSal
	FROM employees.dept_emp demp
	INNER JOIN employees.salaries sal
		ON demp.emp_no = sal.emp_no
		AND sal.to_date > CURDATE()
	WHERE demp.to_date > CURDATE()
	GROUP BY demp.dept_no
)
SELECT demp.emp_no,
	dep.dept_name,
	sal.salary - AvgSal AS diff_sal
FROM cte_avg_sal cte
INNER JOIN employees.dept_emp demp
	ON cte.dept_no = demp.dept_no
    AND demp.to_date > CURDATE()
INNER JOIN employees.salaries sal
	ON demp.emp_no = sal.emp_no
	AND sal.to_date > CURDATE()
INNER JOIN employees.departments dep
		ON demp.dept_no = dep.dept_no
ORDER BY diff_sal DESC
LIMIT 10;

/*7. Для кожного відділу покажіть другого по порядку менеджера.
Необхідно вивести відділ, прізвище ім’я менеджера, дату прийому на роботу менеджера і дату коли він став менеджером відділу*/
WITH cte_managers_num AS
(
	SELECT dept_no,
			emp_no,
			from_date,
			ROW_NUMBER() OVER( PARTITION BY dept_no ORDER BY dept_no, from_date) AS manag
	FROM employees.dept_manager
)
SELECT cte.dept_no,
	CONCAT(emp.first_name, " ", emp.last_name) AS full_name,
    emp.hire_date,
    cte.from_date
FROM cte_managers_num cte
INNER JOIN employees.employees emp
	ON cte.emp_no = emp.emp_no
WHERE cte.manag = 2;

-- Дизайн бази даних

/*1. Створіть базу даних для управління курсами. База має включати наступні таблиці:
- students: student_no, teacher_no, course_no, student_name, email, birth_date.
- teachers: teacher_no, teacher_name, phone_no
- courses: course_no, course_name, start_date, end_date*/


CREATE DATABASE IF NOT EXISTS Step_Project;

USE Step_Project;

CREATE TABLE IF NOT EXISTS teachers(
	teacher_no INT AUTO_INCREMENT PRIMARY KEY,
    teacher_name VARCHAR(100) NOT NULL,
    phone_no VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS courses(
	course_no INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    start_date DATE,
    end_date DATE
);

CREATE TABLE IF NOT EXISTS students(
    student_no INT AUTO_INCREMENT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    birth_date DATE
);

CREATE TABLE IF NOT EXISTS student_courses(
	student_no INT,
	course_no INT,
	teacher_no INT,
    CONSTRAINT fk_student
		FOREIGN KEY (student_no) REFERENCES students(student_no)
			ON UPDATE CASCADE
			ON DELETE CASCADE,
	CONSTRAINT fk_course
		FOREIGN KEY (course_no) REFERENCES courses(course_no)
			ON UPDATE CASCADE
			ON DELETE CASCADE,
	CONSTRAINT fk_teacher
		FOREIGN KEY (teacher_no) REFERENCES teachers(teacher_no)
			ON UPDATE CASCADE
			ON DELETE CASCADE
);

DROP TABLE IF EXISTS student_courses;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS teachers;
DROP TABLE IF EXISTS courses;

-- 2. Додайте будь-які данні (7-10 рядків) в кожну таблицю.
START TRANSACTION;

INSERT INTO teachers(teacher_name, phone_no)
VALUES
	("Volodymir Zelensky", "+38039-111-2222"),
	("Yulia Svyrydenko", "+38067-111-2222"),
    ("Ruslan Stefanchuk", "+38068-111-2222"),
    ("Kirilo Budanov", "+38077-111-2222"),
    ("Denys Shmyhal", "+38096-111-2222"),
    ("Stanislav Kravchenko", "+38097-111-2222"),
    ("Rustem Umerov", "+38098-111-2222");

/*SELECT *
FROM step_project.teachers;*/

INSERT INTO courses(course_name, start_date, end_date)
VALUES
	("International relations", '2026-01-01', '2026-02-02'),
    ("Soldiery", '2026-03-03', '2026-04-04'),
    ("Legal Studies", '2026-05-05', '2026-06-06');

/*SELECT *
FROM step_project.courses;*/

INSERT INTO students(student_name, email, birth_date)
VALUES
	("Tetyana Lieberman", "tina.karol@ukr.net", '1985-01-25'),
	("Artem Pivovarov", "brovarov@ukr.net", '1991-06-28'),
	("Nadia Dorofeeva", "dorofeeva@ukr.net", '1990-04-21'),
	("Solomiya Opryshko", "clavdia.petrivna@ukr.net", '2005-08-13'),
	("Olga Polyakova", "olya.polyakova@ukr.net", '1979-01-17'),
    ("Dmitry Monatyk", "monatik@ukr.net", '1986-04-01'),
    ("Yaroslav Karpuk", "yaktak@ukr.net", '2005-05-05');
    
/*SELECT *
FROM step_project.students;*/
    
INSERT INTO student_courses(student_no, teacher_no, course_no)
VALUES
	(1, 3, 3),
	(2, 6, 3),
	(3, 1, 1),
	(4, 7, 2),
	(5, 2, 1),
    (6, 4, 2),
    (7, 5, 1),
    (2, 4, 2),
    (1, 5, 1),
    (5, 3, 3);

/*SELECT *
FROM step_project.student_courses;*/

COMMIT;

-- 3. По кожному викладачу покажіть кількість студентів з якими він працював
SELECT tchr.teacher_name,
    COUNT(stcr.student_no)
FROM step_project.student_courses stcr
INNER JOIN step_project.teachers tchr
	ON stcr.teacher_no = tchr.teacher_no
GROUP BY tchr.teacher_name;

-- 4. Спеціально зробіть 3 дубляжі в таблиці students (додайте ще 3 однакові рядки)
START TRANSACTION;

INSERT INTO students(student_name, email, birth_date)
VALUES
	("Artem Pivovarov", "brovarov@ukr.net", '1991-06-28'),
	("Nadia Dorofeeva", "dorofeeva@ukr.net", '1990-04-21'),
	("Solomiya Opryshko", "clavdia.petrivna@ukr.net", '2005-08-13');
 
 COMMIT;
 
SELECT student_no,
	student_name,
    email,
    birth_date
FROM step_project.students
ORDER BY student_no DESC
LIMIT 3;
 
-- 5. Напишіть запит який виведе дублюючі рядки в таблиці students
SELECT student_name,
	email,
	birth_date,
    COUNT(*) AS dupl
FROM step_project.students
GROUP BY student_name,
	email,
	birth_date
HAVING dupl > 1;
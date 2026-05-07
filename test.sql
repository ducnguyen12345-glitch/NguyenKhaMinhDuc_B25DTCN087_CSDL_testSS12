CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

-- PHẦN A
-- Câu 1: Tạo View ViewStutudentBasic hiển thị: StutudentID, FullName, vàDeptNtName. 
-- Sau đó viết lệnh truruy vấn toàn bộ dữ dữ liệu từ từ ViView này.
create view ViewStudentBasic
as select 
	s.StudentID, 
    s.FullName, 
    d.DeptName
from Department d
join Student s on s.DeptID = d.DeptID;

select * from ViewStudentBasic;

-- Câu 2: Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
create index idxFullName
on Student(FullName);

-- Câu 3: Viết Stored Procedure GetStudentsIT (không có tham số).
Delimiter //
create procedure GetStudentsIT()
begin
	select s.StudentID, s.FullName, s.Gender, s.BirthDate, d.DeptName
    from Student s
    join Department d on s.DeptID = d.DeptID
    where d.DeptID = 'IT';
end //
Delimiter ;

call GetStudentsIT();

-- Phần B
-- Câu 4:
-- ● a) Tạo View ViewStudentCountByDept hiển thị: 
-- DeptName,TotalStudents (số lượng sinh viên của mỗi khoa).
create view ViewStudentCountByDept
as select
	d.DeptName,
    count(s.StudentID) as TotalStudents
from Department d
join Student s on s.DeptID = d.DeptID
group by d.DeptID

-- ● b) Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
order by  count(s.StudentID) desc
limit 1;

select * from ViewStudentCountByDept;


-- Câu 5:
-- ● a) Viết Stored Procedudure GetTopScoreStudent với tham số: 
-- IN varCourseID VARCHAR(6).
Delimiter //
create procedure GetTopScoreStudent(
	in varCourseID VARCHAR(6)
)
begin
	select s.FullName, c.CourseName, e.Score
    from Student s
    join Course c on e.CourseID = c.CourseID
    join Enrollment e on e.StudentID = s.StudentID
    where c.CourseID = varCourseID
    group by c.CourseID
    order by e.Score desc
    limit 1;
end //
Delimiter ;

call GetTopScoreStudent('C00001');

-- PHẦN C 
-- Câu 6:
-- a) Tạo VIEW: Tạo ViView ViViewITEnrollmentDB hiển thị các sinh viênthuộc khkhoa IT đăng ký ký môn C00001. View phải có ràng buộc WITHCHECK OPTION.
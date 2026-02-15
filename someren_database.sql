-- Created by GitHub Copilot in SSMS - review carefully before executing
/*
Creates the someren_database and all tables/constraints for the Someren project.
*/
-- Create database in server default data/log directories
CREATE DATABASE [someren_database]
ON PRIMARY
( NAME = N'someren_database_Data',
  FILENAME = N'C:\Users\milad\someren_database.mdf',
  SIZE = 10240KB, -- 10 MB
  FILEGROWTH = 10240KB )
LOG ON
( NAME = N'someren_database_Log',
  FILENAME = N'C:\Users\milad\someren_database_log.ldf',
  SIZE = 5120KB, -- 5 MB
  FILEGROWTH = 10240KB );

-- Drop child tables first (safe to re-run)
DROP TABLE IF EXISTS [someren_database].dbo.LecturerActivity;
DROP TABLE IF EXISTS [someren_database].dbo.StudentActivity;
DROP TABLE IF EXISTS [someren_database].dbo.[Order];
DROP TABLE IF EXISTS [someren_database].dbo.Lecturer;
DROP TABLE IF EXISTS [someren_database].dbo.Student;
DROP TABLE IF EXISTS [someren_database].dbo.Activity;
DROP TABLE IF EXISTS [someren_database].dbo.Drink;
DROP TABLE IF EXISTS [someren_database].dbo.Room;
DROP TABLE IF EXISTS [someren_database].dbo.Building;

-- Building
CREATE TABLE [someren_database].dbo.Building (
    building_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Building PRIMARY KEY,
    name NVARCHAR(200) NOT NULL
);

-- Room
CREATE TABLE [someren_database].dbo.Room (
    room_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Room PRIMARY KEY,
    floor INT NOT NULL,
    room_type VARCHAR(20) NOT NULL CONSTRAINT CK_Room_RoomType CHECK (room_type IN ('single','dormitory')),
    capacity INT NOT NULL,
    building_id INT NOT NULL CONSTRAINT FK_Room_Building REFERENCES [someren_database].dbo.Building(building_id)
);

-- Activity
CREATE TABLE [someren_database].dbo.Activity (
    activity_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Activity PRIMARY KEY,
    name NVARCHAR(200) NOT NULL,
    day VARCHAR(20) NOT NULL,
    time_of_day TIME NOT NULL
);

-- Student
CREATE TABLE [someren_database].dbo.Student (
    student_number INT NOT NULL CONSTRAINT PK_Student PRIMARY KEY,   -- natural key per requirements
    first_name NVARCHAR(100) NOT NULL,
    last_name NVARCHAR(100) NOT NULL,
    phone_number VARCHAR(30) NULL,
    class NVARCHAR(100) NULL,
    room_id INT NOT NULL CONSTRAINT FK_Student_Room REFERENCES [someren_database].dbo.Room(room_id)
);

-- Lecturer
CREATE TABLE [someren_database].dbo.Lecturer (
    lecturer_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Lecturer PRIMARY KEY,
    first_name NVARCHAR(100) NOT NULL,
    last_name NVARCHAR(100) NOT NULL,
    phone_number VARCHAR(30) NULL,
    age TINYINT NULL,
    room_id INT NOT NULL CONSTRAINT FK_Lecturer_Room REFERENCES [someren_database].dbo.Room(room_id),
    CONSTRAINT UQ_Lecturer_Room UNIQUE (room_id)
);

-- StudentActivity (many-to-many)
CREATE TABLE [someren_database].dbo.StudentActivity (
    student_number INT NOT NULL,
    activity_id INT NOT NULL,
    CONSTRAINT PK_StudentActivity PRIMARY KEY (student_number, activity_id),
    CONSTRAINT FK_StudentActivity_Student FOREIGN KEY (student_number) REFERENCES [someren_database].dbo.Student(student_number),
    CONSTRAINT FK_StudentActivity_Activity FOREIGN KEY (activity_id) REFERENCES [someren_database].dbo.Activity(activity_id)
);

-- LecturerActivity (many-to-many)
CREATE TABLE [someren_database].dbo.LecturerActivity (
    lecturer_id INT NOT NULL,
    activity_id INT NOT NULL,
    CONSTRAINT PK_LecturerActivity PRIMARY KEY (lecturer_id, activity_id),
    CONSTRAINT FK_LecturerActivity_Lecturer FOREIGN KEY (lecturer_id) REFERENCES [someren_database].dbo.Lecturer(lecturer_id),
    CONSTRAINT FK_LecturerActivity_Activity FOREIGN KEY (activity_id) REFERENCES [someren_database].dbo.Activity(activity_id)
);

-- Drink
CREATE TABLE [someren_database].dbo.Drink (
    drink_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Drink PRIMARY KEY,
    name NVARCHAR(200) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    vat_percentage TINYINT NOT NULL CONSTRAINT CK_Drink_VAT CHECK (vat_percentage IN (9,21)),
    stock INT NOT NULL,
    alcoholic BIT NOT NULL CONSTRAINT CK_Drink_Alcoholic CHECK (alcoholic IN (0,1))
);

-- Order
CREATE TABLE [someren_database].dbo.[Order] (
    order_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Order PRIMARY KEY,
    quantity INT NOT NULL CONSTRAINT CK_Order_Quantity CHECK (quantity > 0), -- quantity must be positive
    student_number INT NOT NULL CONSTRAINT FK_Order_Student REFERENCES [someren_database].dbo.Student(student_number),
    drink_id INT NOT NULL CONSTRAINT FK_Order_Drink REFERENCES [someren_database].dbo.Drink(drink_id)
);
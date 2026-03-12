-- Room
CREATE TABLE dbo.Room (
    room_id INT IDENTITY(1,1) CONSTRAINT PK_Room  NOT NULL PRIMARY KEY,
    floor INT NOT NULL,
    room_type VARCHAR(20) NOT NULL CHECK (room_type IN ('single','dormitory')),
    capacity INT NOT NULL,
    building_Name varchar(20) NOT NULL
);

-- Activity
CREATE TABLE dbo.Activity (
    activity_id INT IDENTITY(1,1) CONSTRAINT PK_Activity NOT NULL PRIMARY KEY,
    name NVARCHAR(200) NOT NULL,
    day VARCHAR(20) NOT NULL,
    time_of_day TIME NOT NULL
);

-- Student
CREATE TABLE dbo.Student(
student_number INT CONSTRAINT PK_Student NOT NULL PRIMARY KEY,
first_name NVARCHAR(100) NOT NULL,
last_name NVARCHAR(100) NOT NULL,
phone_number VARCHAR(30) NULL,
class NVARCHAR(20) NOT NULL,
room_id INT NOT NULL CONSTRAINT FK_Student_Room REFERENCES dbo.Room(room_id)
);

-- Lecturer
CREATE TABLE dbo.Lecturer (
    lecturer_id INT IDENTITY(1,1) CONSTRAINT PK_Lecturer NOT NULL PRIMARY KEY,
    first_name NVARCHAR(100) NOT NULL,
    last_name NVARCHAR(100) NOT NULL,
    phone_number VARCHAR(30) NULL,
    age TINYINT NULL,
    room_id INT NOT NULL CONSTRAINT FK_Lecturer_Room REFERENCES dbo.Room(room_id),
    CONSTRAINT UQ_Lecturer_Room UNIQUE (room_id)
);

-- StudentActivity (many-to-many)
CREATE TABLE dbo.StudentActivity (
    student_number INT NOT NULL,
    activity_id INT NOT NULL,
    CONSTRAINT PK_StudentActivity PRIMARY KEY (student_number, activity_id),
    CONSTRAINT FK_StudentActivity_Student FOREIGN KEY (student_number) REFERENCES dbo.Student(student_number),
    CONSTRAINT FK_StudentActivity_Activity FOREIGN KEY (activity_id) REFERENCES dbo.Activity(activity_id)
);

-- LecturerActivity (many-to-many)
CREATE TABLE dbo.LecturerActivity (
    lecturer_id INT NOT NULL,
    activity_id INT NOT NULL,
    CONSTRAINT PK_LecturerActivity PRIMARY KEY (lecturer_id, activity_id),
    CONSTRAINT FK_LecturerActivity_Lecturer FOREIGN KEY (lecturer_id) REFERENCES dbo.Lecturer(lecturer_id),
    CONSTRAINT FK_LecturerActivity_Activity FOREIGN KEY (activity_id) REFERENCES dbo.Activity(activity_id)
);

-- Drink
CREATE TABLE dbo.Drink (
    drink_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Drink PRIMARY KEY,
    name NVARCHAR(200) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    vat_percentage TINYINT NOT NULL CONSTRAINT CK_Drink_VAT CHECK (vat_percentage IN (9,21)),
    stock INT NOT NULL,
    alcoholic BIT NOT NULL CONSTRAINT CK_Drink_Alcoholic CHECK (alcoholic IN (0,1))
);

-- Order
CREATE TABLE dbo.[Order] (
    order_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Order PRIMARY KEY,
    quantity INT NOT NULL CONSTRAINT CK_Order_Quantity CHECK (quantity > 0), -- quantity must be positive
    student_number INT NOT NULL CONSTRAINT FK_Order_Student REFERENCES dbo.Student(student_number),
    drink_id INT NOT NULL CONSTRAINT FK_Order_Drink REFERENCES dbo.Drink(drink_id)
);

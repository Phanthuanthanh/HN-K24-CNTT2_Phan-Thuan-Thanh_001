create database hospital;
use hospital;
drop database hospital;
-- phần 1 – tạo cơ sở dữ liệu và chèn dữ liệu 
-- 1. tạo bảng 
-- tạo bảng patients
create table patients (
    patient_id varchar(10) primary key,     
    full_name varchar(100) not null,         
    dob date not null,                      
    gender enum('male', 'female', 'other'),   
    phone varchar(15) not null unique,        
    address varchar(200) not null             
);

-- tạo bảng doctors
create table doctors (
    doctor_id varchar(10) primary key,       
    full_name varchar(100) not null,          
    specialization varchar(50) not null,     
    years_of_experience int check (years_of_experience >= 0), 
    consultation_fee decimal(10,2) not null
        check (consultation_fee >= 0)         
);

-- tạo bảng appointments
create table appointments (
    appointment_id int auto_increment primary key, 
    patient_id varchar(10),                        
    doctor_id varchar(10),                         
    appointment_date timestamp not null,            
    status enum('scheduled','completed','cancelled'), 

    foreign key (patient_id) references patients(patient_id),
    foreign key (doctor_id) references doctors(doctor_id)
);

-- tạo bảng payments
create table payments (
    payment_id int auto_increment primary key, 
    appointment_id int unique,                 
    payment_method varchar(50) not null,      
    payment_date timestamp default current_timestamp, 
    amount decimal(10,2) not null check (amount >= 0), 

    foreign key (appointment_id) references appointments(appointment_id)
);
-- 2. chèn dữ liệu 
-- dữ liệu patients
insert into patients values
('p001','nguyen van an','1995-03-15','male','0912345678','hanoi, vietnam'),
('p002','tran thi binh','1998-07-22','female','0923456789','ho chi minh, vietnam'),
('p003','le minh chau','2000-12-05','other','0934567890','da nang, vietnam' ),
('p004','pham hoang duc','1987-09-10','male','0945678901','can tho, vietnam'),
('p005','vu thi hoa','1992-01-28','female','0956789012','hai phong, vietnam');

-- dữ liệu doctors
insert into doctors values
('d001','nguyen van minh','nội',10,500.00),
('d002','tran thi lan','ngoại',15,700.00),
('d003','le hoang nam','nhi',8,400.00),
('d004','pham quang huy','tim mạch',20,900.00),
('d005','vu thi mai','da liễu',5,350.00),
('d006','nguyen thanh tung','thần kinh',12,800.00),
('d007','do minh khoa','chấn thương',7,450.00 ),
('d008','bui ngoc anh','sản khoa',18,850.00);

-- dữ liệu appointments
insert into appointments
(appointment_id, patient_id, doctor_id, appointment_date, status) values
(1,'p001','d001','2025-03-01 08:00:00','completed'),
(2,'p002','d002','2025-03-01 09:30:00','completed'),
(3,'p003','d003','2025-03-02 10:00:00','scheduled'),
(4,'p004','d004','2025-03-02 14:00:00','completed' ),
(5,'p005','d005','2025-03-03 15:30:00','cancelled'),
(7,'p001','d002','2025-03-04 17:00:00','completed'),
(9,'p002','d008','2025-03-05 12:00:00','completed');

-- dữ liệu payments
insert into payments
(payment_id, appointment_id, payment_method, payment_date, amount) values
(1,1,'cash','2025-03-01 08:45:00',500.00 ),
(2,2,'credit card','2025-03-01 10:00:00',700.00),
(3,4,'bank transfer','2025-03-02 15:00:00',900.00),
(4,7,'credit card','2025-03-04 11:00:00',700.00),
(5,9,'cash','2025-03-05 14:00:00',850.00);

-- 3. cập nhật số điện thoại bệnh nhân p003
update patients
set phone = '0999888777'
where patient_id = 'p003';

-- 4. bác sĩ d001: tăng 1 năm kinh nghiệm, tăng phí khám 20%
update doctors
set years_of_experience = years_of_experience + 1,
    consultation_fee = consultation_fee * 1.2
where doctor_id = 'd001';

-- 5. xóa lịch hẹn bị hủy trước 2025-03-01
delete from appointments
where status = 'cancelled';

-- phần 2 - truy vấn dữ liệu cơ bản
-- 6. bác sĩ có hơn 5 năm kinh nghiệm
select doctor_id, full_name, specialization
from doctors
where years_of_experience > 5;

-- 7. bệnh nhân có tên chứa "nguyen"
select patient_id, full_name, phone
from patients
where full_name like '%nguyen%';

-- 8. danh sách lịch hẹn sắp xếp theo ngày tăng dần
select appointment_id, appointment_date, status
from appointments
order by appointment_date asc;

-- 9.  3 bản ghi đầu tiên thanh toán bằng cash
select *
from payments
where payment_method = 'cash'
limit 3;

-- 10. bỏ qua 1 bản ghi đầu, lấy 3 bản ghi tiếp theo
select doctor_id, full_name
from doctors
limit 3 offset 1;

-- phần 3 - truy vấn dữ liệu nâng cao
-- 11. lịch hẹn completed
select a.appointment_id,
       p.full_name as patient_name,
       d.full_name as doctor_name,
       a.status
from appointments a
join patients p on a.patient_id = p.patient_id
join doctors d on a.doctor_id = d.doctor_id
where a.status = 'completed';

-- 12. tất cả bác sĩ (bao gồm chưa có lịch hẹn)
select d.doctor_id, d.full_name, a.appointment_id
from doctors d
left join appointments a
on d.doctor_id = a.doctor_id;

--   13. tổng doanh thu theo phương thức thanh toán
select payment_method,
       sum(amount) as total_revenue
from payments
group by payment_method;

-- 15. bác sĩ có phí khám cao hơn trung bình
select doctor_id, full_name, consultation_fee
from doctors
where consultation_fee >
      (select avg(consultation_fee) from doctors);

-- 16. bệnh nhân từng khám chuyên khoa tim mạch
select distinct p.patient_id, p.full_name
from patients p
join appointments a on p.patient_id = a.patient_id
join doctors d on a.doctor_id = d.doctor_id
where d.specialization = 'tim mạch';

-- 17. thông tin tổng hợp lịch hẹn + thanh toán
select a.appointment_id,
       p.full_name as patient_name,
       d.full_name as doctor_name,
       pay.payment_method,
       pay.amount
from appointments a
join patients p on a.patient_id = p.patient_id
join doctors d on a.doctor_id = d.doctor_id
left join payments pay on a.appointment_id = pay.appointment_id;


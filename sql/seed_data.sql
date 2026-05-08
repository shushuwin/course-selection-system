-- School 基础数据、测试账号、教务演示数据

insert into sys_dept(dept_id, parent_id, ancestors, dept_name, order_num, leader, phone, email, status, del_flag, create_by, create_time, update_by, update_time) values
(100, 0, '0', '教务管理系统', 0, '教务办', '65340000', '', '0', '0', 'admin', sysdate(), '', null),
(101, 100, '0,100', '计算机学院', 1, '教务办', '65347567', '', '0', '0', 'admin', sysdate(), '', null),
(102, 100, '0,100', '通信学院', 2, '教务办', '65341234', '', '0', '0', 'admin', sysdate(), '', null),
(103, 100, '0,100', '材料学院', 3, '教务办', '65347890', '', '0', '0', 'admin', sysdate(), '', null),
(104, 100, '0,100', '教务处', 4, '教务办', '65340001', '', '0', '0', 'admin', sysdate(), '', null),
(105, 100, '0,100', '学生工作处', 5, '学工办', '65340002', '', '0', '0', 'admin', sysdate(), '', null)
on duplicate key update parent_id = values(parent_id), ancestors = values(ancestors), dept_name = values(dept_name), order_num = values(order_num), leader = values(leader), phone = values(phone), status = values(status), del_flag = values(del_flag);
delete from sys_dept where dept_id in (106, 107, 108, 109, 2001, 2002, 2003);

update sys_user set dept_id = 104, nick_name = '管理员' where user_id = 1;
update sys_user set dept_id = 105, nick_name = '测试员' where user_id = 2;

insert into sys_user values(2101, 101, '0101', '陈迪茂', '00', '', '', '0', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '教师账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(2102, 101, '0102', '马小红', '00', '', '', '1', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '教师账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(2103, 101, '0103', '吴宝钢', '00', '', '', '0', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '教师账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(2201, 102, '0201', '张心颖', '00', '', '', '1', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '教师账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);

insert into sys_user values(3101, 102, '1101', '李明', '00', '', '13613005486', '0', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '学生账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(3102, 101, '1102', '刘晓明', '00', '', '18913457890', '0', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '学生账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(3103, 101, '1103', '张颖', '00', '', '18826490423', '1', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '学生账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(3104, 101, '1104', '刘晶晶', '00', '', '13331934111', '1', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '学生账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(3105, 101, '1105', '刘成刚', '00', '', '18015872567', '0', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '学生账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(3106, 101, '1106', '李二丽', '00', '', '18107620945', '1', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '学生账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);
insert into sys_user values(3107, 101, '1107', '张晓峰', '00', '', '13912341078', '0', '', '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.', '0', '0', '', null, sysdate(), 'admin', sysdate(), '', null, '学生账号') on duplicate key update dept_id=values(dept_id), nick_name=values(nick_name);

insert ignore into sys_user_role values(2101, 101),(2102, 101),(2103, 101),(2201, 101),(3101, 102),(3102, 102),(3103, 102),(3104, 102),(3105, 102),(3106, 102),(3107, 102);

insert into edu_term(term_id, term_name, start_date, end_date, is_current, selection_open, status, create_by, create_time) values
(1,'2012-2013秋季','2012-09-01','2013-01-15','0','0','0','admin',sysdate()),
(2,'2012-2013冬季','2013-02-20','2013-06-30','0','0','0','admin',sysdate()),
(3,'2013-2014秋季','2013-09-01','2014-01-15','0','0','0','admin',sysdate()),
(4,'2013-2014冬季','2014-02-20','2014-06-30','0','0','0','admin',sysdate()),
(5,'2025-2026春季','2026-02-20','2026-06-30','1','1','0','admin',sysdate());

insert into edu_course(course_id, course_code, course_name, credit, credit_hours, course_type, score_type, dept_id, status, create_by, create_time) values
(1,'08305001','离散数学',4,40,'必修','百分制',101,'0','admin',sysdate()),
(2,'08305002','数据库原理',4,50,'必修','百分制',101,'0','admin',sysdate()),
(3,'08305003','数据结构',4,50,'必修','百分制',101,'0','admin',sysdate()),
(4,'08305004','系统结构',6,60,'必修','百分制',101,'0','admin',sysdate()),
(5,'08301001','分子物理学',4,40,'选修','百分制',103,'0','admin',sysdate()),
(6,'08302001','通信学',3,30,'选修','百分制',102,'0','admin',sysdate());

insert into edu_teacher(teacher_id, teacher_no, user_id, teacher_name, sex, title, dept_id, status, create_by, create_time) values
(1,'0101',2101,'陈迪茂','0','副教授',101,'0','admin',sysdate()),
(2,'0102',2102,'马小红','1','讲师',101,'0','admin',sysdate()),
(3,'0201',2201,'张心颖','1','教授',102,'0','admin',sysdate()),
(4,'0103',2103,'吴宝钢','0','讲师',101,'0','admin',sysdate());

insert into edu_student(student_id, student_no, user_id, student_name, sex, dept_id, major, grade_year, max_credit, status, create_by, create_time) values
(1,'1101',3101,'李明','0',102,'通信工程',2025,30,'0','admin',sysdate()),
(2,'1102',3102,'刘晓明','0',101,'计算机科学与技术',2025,30,'0','admin',sysdate()),
(3,'1103',3103,'张颖','1',101,'计算机科学与技术',2025,30,'0','admin',sysdate()),
(4,'1104',3104,'刘晶晶','1',101,'计算机科学与技术',2025,30,'0','admin',sysdate()),
(5,'1105',3105,'刘成刚','0',101,'计算机科学与技术',2025,30,'0','admin',sysdate()),
(6,'1106',3106,'李二丽','1',101,'计算机科学与技术',2025,30,'0','admin',sysdate()),
(7,'1107',3107,'张晓峰','0',101,'计算机科学与技术',2025,30,'0','admin',sysdate());

insert into edu_open_course(open_course_id, term_id, course_id, teacher_id, classroom, time_slot, capacity, selected_count, status, create_by, create_time) values
(1,5,2,1,'A101','星期四1-4',3,0,'0','admin',sysdate()),
(2,5,3,2,'A102','星期二5-8',60,0,'0','admin',sysdate()),
(3,5,1,4,'A103','星期三5-8',60,0,'0','admin',sysdate()),
(4,5,6,3,'B201','星期一5-8',60,0,'0','admin',sysdate());

insert into edu_credit_rule(dept_id, major, course_type, required_credit, create_by, create_time) values
(101,'计算机科学与技术','必修',80,'admin',sysdate()),
(101,'计算机科学与技术','选修',20,'admin',sysdate()),
(102,'通信工程','必修',70,'admin',sysdate());

update sys_user set password = '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.' where user_name = 'admin';

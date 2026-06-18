-- 教学事务管理系统完整测试数据
-- 目标：覆盖管理员、教师、学生三类角色，以及系统管理和教务业务全部核心模块。
-- 执行特点：只做 insert / update / upsert，不执行 delete / truncate，可重复导入。

set names utf8mb4;
set sql_safe_updates = 0;

start transaction;

set @pwd_123456 = '$2a$10$ZSgKtaqmg90.lAzpeVCEueZ2dEOf5Z5b42hMtnP.eCvtADOYUVWK.';

-- =========================================================
-- 1. 管理员功能测试数据：部门、岗位、角色、用户、参数、字典、公告、任务、日志
-- =========================================================

insert into sys_dept(dept_id, parent_id, ancestors, dept_name, order_num, leader, phone, email, status, del_flag, create_by, create_time, update_by, update_time) values
(9000, 0, '0', '测试大学', 90, '测试校长', '13800009000', 'test-univ@example.com', '0', '0', 'admin', sysdate(), 'admin', sysdate()),
(9001, 9000, '0,9000', '测试计算机学院', 1, '张教务', '13800009001', 'cs@example.com', '0', '0', 'admin', sysdate(), 'admin', sysdate()),
(9002, 9000, '0,9000', '测试通信学院', 2, '李教务', '13800009002', 'comm@example.com', '0', '0', 'admin', sysdate(), 'admin', sysdate()),
(9003, 9000, '0,9000', '测试教务处', 3, '王管理员', '13800009003', 'office@example.com', '0', '0', 'admin', sysdate(), 'admin', sysdate()),
(9004, 9000, '0,9000', '测试学生工作处', 4, '赵辅导员', '13800009004', 'student@example.com', '0', '0', 'admin', sysdate(), 'admin', sysdate()),
(9005, 9000, '0,9000', '测试停用学院', 5, '停用负责人', '13800009005', 'disabled@example.com', '1', '0', 'admin', sysdate(), 'admin', sysdate())
on duplicate key update
  parent_id = values(parent_id),
  ancestors = values(ancestors),
  dept_name = values(dept_name),
  order_num = values(order_num),
  leader = values(leader),
  phone = values(phone),
  email = values(email),
  status = values(status),
  del_flag = values(del_flag),
  update_by = values(update_by),
  update_time = values(update_time);

insert into sys_post(post_id, post_code, post_name, post_sort, status, create_by, create_time, update_by, update_time, remark) values
(9001, 'test_admin', '测试教务管理员', 1, '0', 'admin', sysdate(), 'admin', sysdate(), '用于管理员模块测试'),
(9002, 'test_teacher', '测试任课教师', 2, '0', 'admin', sysdate(), 'admin', sysdate(), '用于教师模块测试'),
(9003, 'test_student', '测试学生', 3, '0', 'admin', sysdate(), 'admin', sysdate(), '用于学生模块测试'),
(9004, 'test_disabled', '测试停用岗位', 4, '1', 'admin', sysdate(), 'admin', sysdate(), '用于状态筛选测试')
on duplicate key update
  post_code = values(post_code),
  post_name = values(post_name),
  post_sort = values(post_sort),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into sys_role(role_id, role_name, role_key, role_sort, data_scope, menu_check_strictly, dept_check_strictly, status, del_flag, create_by, create_time, update_by, update_time, remark) values
(9000, '测试教务管理员', 'edu_admin', 2, '1', 1, 1, '0', '0', 'admin', sysdate(), 'admin', sysdate(), '用于管理员全流程功能测试'),
(101, '教师', 'teacher', 3, '2', 1, 1, '0', '0', 'admin', sysdate(), 'admin', sysdate(), '教务教师角色'),
(102, '学生', 'student', 4, '2', 1, 1, '0', '0', 'admin', sysdate(), 'admin', sysdate(), '教务学生角色'),
(9001, '测试只读管理员', 'test_readonly_admin', 90, '1', 1, 1, '0', '0', 'admin', sysdate(), 'admin', sysdate(), '用于管理员权限边界测试')
on duplicate key update
  role_name = values(role_name),
  role_key = values(role_key),
  role_sort = values(role_sort),
  data_scope = values(data_scope),
  status = values(status),
  del_flag = values(del_flag),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into sys_user(user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, login_ip, login_date, pwd_update_date, create_by, create_time, update_by, update_time, remark) values
(9001, 9003, 'test_admin', '测试管理员', '00', 'test_admin@example.com', '13810009001', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '管理员功能全流程测试账号'),
(9002, 9003, 'test_auditor', '测试审计员', '00', 'test_auditor@example.com', '13810009002', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '只读和日志审计测试账号'),
(9101, 9001, 'test_teacher01', '教师-数据库', '00', 'teacher01@example.com', '13810009101', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '教师功能测试账号：课程、成绩、通知'),
(9102, 9001, 'test_teacher02', '教师-Java', '00', 'teacher02@example.com', '13810009102', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '教师功能测试账号：多门课程'),
(9103, 9001, 'test_teacher03', '教师-数据结构', '00', 'teacher03@example.com', '13810009103', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '教师功能测试账号：申诉审核链路'),
(9104, 9002, 'test_teacher04', '教师-人工智能', '00', 'teacher04@example.com', '13810009104', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '教师功能测试账号：跨学院课程'),
(9105, 9001, 'test_teacher05', '教师-软件工程', '00', 'teacher05@example.com', '13810009105', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '教师功能测试账号：等级制成绩'),
(9201, 9001, 'test_student01', '学生-优秀', '00', 'student01@example.com', '13810009201', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：成绩优秀'),
(9202, 9001, 'test_student02', '学生-良好', '00', 'student02@example.com', '13810009202', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：选课满员'),
(9203, 9001, 'test_student03', '学生-补考', '00', 'student03@example.com', '13810009203', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：补考通过'),
(9204, 9001, 'test_student04', '学生-退课', '00', 'student04@example.com', '13810009204', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：退课记录'),
(9205, 9001, 'test_student05', '学生-挂科', '00', 'student05@example.com', '13810009205', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：不及格成绩'),
(9206, 9002, 'test_student06', '学生-通信', '00', 'student06@example.com', '13810009206', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：通信工程'),
(9207, 9002, 'test_student07', '学生-跨选', '00', 'student07@example.com', '13810009207', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：跨学院选课'),
(9208, 9001, 'test_student08', '学生-等级制', '00', 'student08@example.com', '13810009208', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：等级制成绩'),
(9209, 9001, 'test_student09', '学生-通知', '00', 'student09@example.com', '13810009209', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：通知阅读'),
(9210, 9002, 'test_student10', '学生-二级制', '00', 'student10@example.com', '13810009210', '1', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：二级制成绩'),
(9211, 9001, 'test_student11', '学生-待录入', '00', 'student11@example.com', '13810009211', '0', '', @pwd_123456, '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生功能测试账号：成绩待录入'),
(9212, 9005, 'test_student12_disabled', '学生-停用', '00', 'student12@example.com', '13810009212', '1', '', @pwd_123456, '1', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), 'admin', sysdate(), '学生账号停用筛选测试')
on duplicate key update
  dept_id = values(dept_id),
  nick_name = values(nick_name),
  email = values(email),
  phonenumber = values(phonenumber),
  sex = values(sex),
  password = values(password),
  status = values(status),
  del_flag = values(del_flag),
  login_ip = values(login_ip),
  login_date = values(login_date),
  pwd_update_date = values(pwd_update_date),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert ignore into sys_user_role(user_id, role_id) values
(9001, 1), (9001, 9000), (9002, 9001),
(9101, 101), (9102, 101), (9103, 101), (9104, 101), (9105, 101),
(9201, 102), (9202, 102), (9203, 102), (9204, 102), (9205, 102), (9206, 102),
(9207, 102), (9208, 102), (9209, 102), (9210, 102), (9211, 102), (9212, 102);

insert ignore into sys_user_post(user_id, post_id) values
(9001, 9001), (9002, 9001),
(9101, 9002), (9102, 9002), (9103, 9002), (9104, 9002), (9105, 9002),
(9201, 9003), (9202, 9003), (9203, 9003), (9204, 9003), (9205, 9003), (9206, 9003),
(9207, 9003), (9208, 9003), (9209, 9003), (9210, 9003), (9211, 9003), (9212, 9003);

insert ignore into sys_role_dept(role_id, dept_id) values
(9000, 9000), (9000, 9001), (9000, 9002), (9000, 9003), (9000, 9004), (9000, 9005),
(9001, 9000), (9001, 9001), (9001, 9002), (9001, 9003), (9001, 9004),
(101, 9001), (101, 9002),
(102, 9001), (102, 9002), (102, 9004);

insert ignore into sys_role_menu(role_id, menu_id)
select 9000, menu_id
  from sys_menu
 where menu_id between 100 and 107
    or menu_id between 3000 and 3099;

insert ignore into sys_role_menu(role_id, menu_id) values
(9001, 100), (9001, 101), (9001, 102), (9001, 103), (9001, 104), (9001, 105), (9001, 106), (9001, 107),
(9001, 3000), (9001, 3001), (9001, 3002), (9001, 3003), (9001, 3004), (9001, 3005), (9001, 3006),
(9001, 3007), (9001, 3008), (9001, 3009), (9001, 3010), (9001, 3011), (9001, 3012), (9001, 3013), (9001, 3014);

insert ignore into sys_role_menu(role_id, menu_id) values
(101, 3000), (101, 3006), (101, 3007), (101, 3008), (101, 3010), (101, 3012), (101, 3013),
(101, 3035), (101, 3039), (101, 3040), (101, 3041), (101, 3042), (101, 3043), (101, 3044),
(102, 3000), (102, 3009), (102, 3010), (102, 3011), (102, 3012), (102, 3013), (102, 3037), (102, 3038);

insert into sys_config(config_id, config_name, config_key, config_value, config_type, create_by, create_time, update_by, update_time, remark) values
(9001, '测试数据-选课容量预警阈值', 'test.selection.capacity.warnRate', '0.8', 'N', 'admin', sysdate(), 'admin', sysdate(), '管理员参数配置测试'),
(9002, '测试数据-成绩提交开关', 'test.grade.submit.enabled', 'true', 'N', 'admin', sysdate(), 'admin', sysdate(), '成绩流程测试'),
(9003, '测试数据-通知默认可见范围', 'test.notice.default.scope', 'ALL', 'N', 'admin', sysdate(), 'admin', sysdate(), '教学通知测试')
on duplicate key update
  config_name = values(config_name),
  config_key = values(config_key),
  config_value = values(config_value),
  config_type = values(config_type),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into sys_dict_type(dict_id, dict_name, dict_type, status, create_by, create_time, update_by, update_time, remark) values
(9001, '测试用例类型', 'edu_test_case_type', '0', 'admin', sysdate(), 'admin', sysdate(), '用于数据库测试用例分类'),
(9002, '测试审核状态', 'edu_test_audit_status', '0', 'admin', sysdate(), 'admin', sysdate(), '用于申诉审核状态测试')
on duplicate key update
  dict_name = values(dict_name),
  dict_type = values(dict_type),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into sys_dict_data(dict_code, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, status, create_by, create_time, update_by, update_time, remark) values
(9001, 1, '管理员流程', 'ADMIN', 'edu_test_case_type', '', 'primary', 'Y', '0', 'admin', sysdate(), 'admin', sysdate(), '用户、角色、菜单、参数、日志'),
(9002, 2, '教师流程', 'TEACHER', 'edu_test_case_type', '', 'success', 'N', '0', 'admin', sysdate(), 'admin', sysdate(), '开课、申诉、成绩、通知'),
(9003, 3, '学生流程', 'STUDENT', 'edu_test_case_type', '', 'warning', 'N', '0', 'admin', sysdate(), 'admin', sysdate(), '选课、退课、成绩、学分'),
(9004, 1, '待审核', 'PENDING', 'edu_test_audit_status', '', 'warning', 'Y', '0', 'admin', sysdate(), 'admin', sysdate(), '待处理申诉'),
(9005, 2, '已通过', 'APPROVED', 'edu_test_audit_status', '', 'success', 'N', '0', 'admin', sysdate(), 'admin', sysdate(), '审核通过'),
(9006, 3, '已驳回', 'REJECTED', 'edu_test_audit_status', '', 'danger', 'N', '0', 'admin', sysdate(), 'admin', sysdate(), '审核驳回')
on duplicate key update
  dict_sort = values(dict_sort),
  dict_label = values(dict_label),
  dict_value = values(dict_value),
  dict_type = values(dict_type),
  list_class = values(list_class),
  is_default = values(is_default),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into sys_notice(notice_id, notice_title, notice_type, notice_content, status, create_by, create_time, update_by, update_time, remark) values
(9001, '测试公告：管理员数据已初始化', '2', '管理员可验证部门、用户、角色、菜单、参数、字典、公告、日志等模块。', '0', 'test_admin', sysdate(), 'test_admin', sysdate(), '管理员功能测试公告'),
(9002, '测试通知：教师成绩录入提醒', '1', '教师账号可进入成绩管理，查看待录入、已提交和可撤回成绩。', '0', 'test_admin', sysdate(), 'test_admin', sysdate(), '教师功能测试通知'),
(9003, '测试通知：学生选课开放提醒', '1', '学生账号可进入学生选课、学分完成情况、教学通知模块验证数据。', '0', 'test_admin', sysdate(), 'test_admin', sysdate(), '学生功能测试通知')
on duplicate key update
  notice_title = values(notice_title),
  notice_type = values(notice_type),
  notice_content = values(notice_content),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into sys_notice_read(read_id, notice_id, user_id, read_time) values
(9001, 9001, 9001, sysdate()),
(9002, 9002, 9101, sysdate()),
(9003, 9003, 9201, sysdate()),
(9004, 9003, 9209, sysdate())
on duplicate key update
  read_time = values(read_time);

insert into sys_job(job_id, job_name, job_group, invoke_target, cron_expression, misfire_policy, concurrent, status, create_by, create_time, update_by, update_time, remark) values
(9001, '测试数据统计任务', 'DEFAULT', 'ryTask.ryNoParams', '0 0/30 * * * ?', '3', '1', '1', 'admin', sysdate(), 'admin', sysdate(), '用于定时任务列表、启停、日志查看测试'),
(9002, '测试成绩提醒任务', 'DEFAULT', 'ryTask.ryParams(''grade-remind'')', '0 0 8 * * ?', '3', '1', '1', 'admin', sysdate(), 'admin', sysdate(), '用于教师成绩提交提醒测试')
on duplicate key update
  invoke_target = values(invoke_target),
  cron_expression = values(cron_expression),
  misfire_policy = values(misfire_policy),
  concurrent = values(concurrent),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into sys_job_log(job_log_id, job_name, job_group, invoke_target, job_message, status, exception_info, start_time, end_time, create_time) values
(9001, '测试数据统计任务', 'DEFAULT', 'ryTask.ryNoParams', '测试数据统计任务 总共耗时：120毫秒', '0', '', date_sub(sysdate(), interval 10 minute), date_sub(sysdate(), interval 9 minute), sysdate()),
(9002, '测试成绩提醒任务', 'DEFAULT', 'ryTask.ryParams(''grade-remind'')', '测试成绩提醒任务 总共耗时：80毫秒', '0', '', date_sub(sysdate(), interval 8 minute), date_sub(sysdate(), interval 7 minute), sysdate()),
(9003, '测试异常任务', 'DEFAULT', 'ryTask.ryParams(''fail-case'')', '测试异常任务执行失败', '1', '模拟异常：用于任务日志失败状态筛选', date_sub(sysdate(), interval 6 minute), date_sub(sysdate(), interval 5 minute), sysdate())
on duplicate key update
  job_name = values(job_name),
  job_group = values(job_group),
  invoke_target = values(invoke_target),
  job_message = values(job_message),
  status = values(status),
  exception_info = values(exception_info),
  start_time = values(start_time),
  end_time = values(end_time),
  create_time = values(create_time);

insert into gen_table(table_id, table_name, table_comment, sub_table_name, sub_table_fk_name, class_name, tpl_category, tpl_web_type, package_name, module_name, business_name, function_name, function_author, form_col_num, gen_type, gen_path, options, create_by, create_time, update_by, update_time, remark) values
(9001, 'edu_course', '课程', null, null, 'EduCourse', 'crud', 'element-ui', 'com.ruoyi.system.domain.edu', 'edu', 'course', '课程管理', 'test_admin', 2, '0', '/', '{\"parentMenuId\":\"3001\"}', 'admin', sysdate(), 'admin', sysdate(), '代码生成模块测试：课程单表'),
(9002, 'edu_open_course', '开课计划', null, null, 'EduOpenCourse', 'crud', 'element-ui', 'com.ruoyi.system.domain.edu', 'edu', 'openCourse', '开课计划', 'test_admin', 2, '0', '/', '{\"parentMenuId\":\"3006\"}', 'admin', sysdate(), 'admin', sysdate(), '代码生成模块测试：开课计划')
on duplicate key update
  table_name = values(table_name),
  table_comment = values(table_comment),
  class_name = values(class_name),
  tpl_category = values(tpl_category),
  tpl_web_type = values(tpl_web_type),
  package_name = values(package_name),
  module_name = values(module_name),
  business_name = values(business_name),
  function_name = values(function_name),
  function_author = values(function_author),
  form_col_num = values(form_col_num),
  gen_type = values(gen_type),
  gen_path = values(gen_path),
  options = values(options),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into gen_table_column(column_id, table_id, column_name, column_comment, column_type, java_type, java_field, is_pk, is_increment, is_required, is_insert, is_edit, is_list, is_query, query_type, html_type, dict_type, sort, create_by, create_time, update_by, update_time) values
(900101, 9001, 'course_id', '课程ID', 'bigint', 'Long', 'courseId', '1', '1', '1', '0', '0', '0', '0', 'EQ', 'input', '', 1, 'admin', sysdate(), 'admin', sysdate()),
(900102, 9001, 'course_code', '课程代码', 'varchar(32)', 'String', 'courseCode', '0', '0', '1', '1', '1', '1', '1', 'LIKE', 'input', '', 2, 'admin', sysdate(), 'admin', sysdate()),
(900103, 9001, 'course_name', '课程名称', 'varchar(100)', 'String', 'courseName', '0', '0', '1', '1', '1', '1', '1', 'LIKE', 'input', '', 3, 'admin', sysdate(), 'admin', sysdate()),
(900104, 9001, 'credit', '学分', 'decimal(4,1)', 'BigDecimal', 'credit', '0', '0', '1', '1', '1', '1', '0', 'EQ', 'input', '', 4, 'admin', sysdate(), 'admin', sysdate()),
(900105, 9001, 'course_type', '课程类型', 'varchar(32)', 'String', 'courseType', '0', '0', '0', '1', '1', '1', '1', 'EQ', 'select', '', 5, 'admin', sysdate(), 'admin', sysdate()),
(900201, 9002, 'open_course_id', '开课ID', 'bigint', 'Long', 'openCourseId', '1', '1', '1', '0', '0', '0', '0', 'EQ', 'input', '', 1, 'admin', sysdate(), 'admin', sysdate()),
(900202, 9002, 'term_id', '学期ID', 'bigint', 'Long', 'termId', '0', '0', '1', '1', '1', '1', '1', 'EQ', 'input', '', 2, 'admin', sysdate(), 'admin', sysdate()),
(900203, 9002, 'course_id', '课程ID', 'bigint', 'Long', 'courseId', '0', '0', '1', '1', '1', '1', '1', 'EQ', 'input', '', 3, 'admin', sysdate(), 'admin', sysdate()),
(900204, 9002, 'teacher_id', '教师ID', 'bigint', 'Long', 'teacherId', '0', '0', '1', '1', '1', '1', '1', 'EQ', 'input', '', 4, 'admin', sysdate(), 'admin', sysdate()),
(900205, 9002, 'time_slot', '上课时间', 'varchar(64)', 'String', 'timeSlot', '0', '0', '0', '1', '1', '1', '1', 'LIKE', 'input', '', 5, 'admin', sysdate(), 'admin', sysdate())
on duplicate key update
  table_id = values(table_id),
  column_name = values(column_name),
  column_comment = values(column_comment),
  column_type = values(column_type),
  java_type = values(java_type),
  java_field = values(java_field),
  is_pk = values(is_pk),
  is_increment = values(is_increment),
  is_required = values(is_required),
  is_insert = values(is_insert),
  is_edit = values(is_edit),
  is_list = values(is_list),
  is_query = values(is_query),
  query_type = values(query_type),
  html_type = values(html_type),
  dict_type = values(dict_type),
  sort = values(sort),
  update_by = values(update_by),
  update_time = values(update_time);

insert into sys_logininfor(info_id, user_name, ipaddr, login_location, browser, os, status, msg, login_time) values
(9901, 'test_admin', '127.0.0.1', '内网', 'Chrome', 'Windows 11', '0', '管理员登录成功', sysdate()),
(9902, 'test_teacher01', '127.0.0.1', '内网', 'Chrome', 'Windows 11', '0', '教师登录成功', sysdate()),
(9903, 'test_student01', '127.0.0.1', '内网', 'Chrome', 'Windows 11', '0', '学生登录成功', sysdate()),
(9904, 'test_student12_disabled', '127.0.0.1', '内网', 'Chrome', 'Windows 11', '1', '停用账号登录失败', sysdate())
on duplicate key update
  user_name = values(user_name),
  ipaddr = values(ipaddr),
  login_location = values(login_location),
  browser = values(browser),
  os = values(os),
  status = values(status),
  msg = values(msg),
  login_time = values(login_time);

insert into sys_oper_log(oper_id, title, business_type, method, request_method, operator_type, oper_name, dept_name, oper_url, oper_ip, oper_location, oper_param, json_result, status, error_msg, oper_time, cost_time) values
(9901, '用户管理', 1, 'SysUserController.add', 'POST', 1, 'test_admin', '测试教务处', '/system/user', '127.0.0.1', '内网', '{\"userName\":\"test_teacher01\"}', '{\"code\":200,\"msg\":\"操作成功\"}', 0, '', sysdate(), 32),
(9902, '教师管理', 2, 'EduTeacherController.edit', 'PUT', 1, 'test_admin', '测试教务处', '/edu/teacher', '127.0.0.1', '内网', '{\"teacherNo\":\"T9001\"}', '{\"code\":200,\"msg\":\"操作成功\"}', 0, '', sysdate(), 41),
(9903, '学生选课', 1, 'EduSelectionController.select', 'POST', 1, 'test_student01', '测试计算机学院', '/edu/selection/select', '127.0.0.1', '内网', '{\"openCourseId\":9301}', '{\"code\":200,\"msg\":\"选课成功\"}', 0, '', sysdate(), 25),
(9904, '成绩管理', 2, 'EduGradeController.submit', 'PUT', 1, 'test_teacher01', '测试计算机学院', '/edu/grade/submit', '127.0.0.1', '内网', '{\"gradeId\":9501}', '{\"code\":200,\"msg\":\"提交成功\"}', 0, '', sysdate(), 38),
(9905, '课程时间申诉', 3, 'EduScheduleAppealController.audit', 'PUT', 1, 'test_admin', '测试教务处', '/edu/appeal/audit', '127.0.0.1', '内网', '{\"appealId\":9602}', '{\"code\":200,\"msg\":\"审核通过\"}', 0, '', sysdate(), 30),
(9906, '学生选课', 1, 'EduSelectionController.select', 'POST', 1, 'test_student02', '测试计算机学院', '/edu/selection/select', '127.0.0.1', '内网', '{\"openCourseId\":9301}', '{\"code\":500,\"msg\":\"课程容量已满\"}', 1, '容量已满测试', sysdate(), 18),
(9911, '开课计划', 1, 'EduOpenCourseController.add', 'POST', 1, 'test_admin', '测试教务处', '/edu/openCourse', '127.0.0.1', '内网', '{\"termId\":8998,\"courseId\":901,\"teacherId\":9101}', '{\"code\":200,\"msg\":\"历史开课成功\"}', 0, '', '2024-08-20 09:00:00', 33),
(9912, '成绩提交', 2, 'EduGradeController.submit', 'PUT', 1, 'test_teacher01', '测试计算机学院', '/edu/grade/submit/9321', '127.0.0.1', '内网', '{\"openCourseId\":9321}', '{\"code\":200,\"msg\":\"2024秋数据库成绩提交成功\"}', 0, '', '2025-01-10 09:30:00', 44),
(9913, '课程时间申诉', 2, 'EduScheduleAppealController.audit', 'PUT', 1, 'test_admin', '测试教务处', '/edu/appeal/audit', '127.0.0.1', '内网', '{\"appealId\":9604,\"auditStatus\":\"APPROVED\"}', '{\"code\":200,\"msg\":\"历史申诉审核通过\"}', 0, '', '2024-10-12 15:30:00', 28),
(9914, '成绩提交', 2, 'EduGradeController.submit', 'PUT', 1, 'test_teacher03', '测试计算机学院', '/edu/grade/submit/9331', '127.0.0.1', '内网', '{\"openCourseId\":9331}', '{\"code\":200,\"msg\":\"2025春数据结构成绩提交成功\"}', 0, '', '2025-06-20 09:40:00', 40),
(9915, '统计分析', 0, 'EduStatisticsController.distribution', 'GET', 1, 'test_admin', '测试教务处', '/edu/statistics/distribution?openCourseId=9344', '127.0.0.1', '内网', '{\"openCourseId\":9344}', '{\"code\":200,\"msg\":\"查询成功\"}', 0, '', '2026-01-11 10:00:00', 12),
(9916, '学分完成情况', 0, 'EduGradeController.transcript', 'GET', 1, 'test_student01', '测试计算机学院', '/edu/grade/transcript?studentId=9201', '127.0.0.1', '内网', '{\"studentId\":9201}', '{\"code\":200,\"msg\":\"查询成功\"}', 0, '', sysdate(), 15)
on duplicate key update
  title = values(title),
  business_type = values(business_type),
  method = values(method),
  request_method = values(request_method),
  operator_type = values(operator_type),
  oper_name = values(oper_name),
  dept_name = values(dept_name),
  oper_url = values(oper_url),
  oper_param = values(oper_param),
  json_result = values(json_result),
  status = values(status),
  error_msg = values(error_msg),
  oper_time = values(oper_time),
  cost_time = values(cost_time);

-- =========================================================
-- 2. 教务基础模块测试数据：学期、课程、教师、学生
-- =========================================================

update edu_term set is_current = '0' where term_id <> 9001;

insert into edu_term(term_id, term_name, start_date, end_date, is_current, selection_open, status, create_by, create_time, update_by, update_time, remark) values
(8998, '2024-2025秋季学期-历史测试', '2024-09-01', '2025-01-15', '0', '0', '0', 'admin', sysdate(), 'admin', sysdate(), '历史学期，用于累计学分和统计分析'),
(8999, '2024-2025春季学期-历史测试', '2025-02-20', '2025-06-30', '0', '0', '0', 'admin', sysdate(), 'admin', sysdate(), '历史学期，用于跨学期成绩趋势'),
(9000, '2025-2026秋季学期-历史测试', '2025-09-01', '2026-01-15', '0', '0', '0', 'admin', sysdate(), 'admin', sysdate(), '历史学期，用于管理员统计分析'),
(9001, '2026-2027秋季学期-测试', '2026-09-01', '2027-01-15', '1', '1', '0', 'admin', sysdate(), 'admin', sysdate(), '当前学期，选课开放'),
(9002, '2026-2027春季学期-测试', '2027-02-20', '2027-06-30', '0', '0', '0', 'admin', sysdate(), 'admin', sysdate(), '未来学期，选课未开放'),
(9003, '2025-2026春季学期-历史测试', '2026-02-20', '2026-06-30', '0', '0', '0', 'admin', sysdate(), 'admin', sysdate(), '历史学期，成绩归档')
on duplicate key update
  term_name = values(term_name),
  start_date = values(start_date),
  end_date = values(end_date),
  is_current = values(is_current),
  selection_open = values(selection_open),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_course(course_id, course_code, course_name, credit, credit_hours, course_type, score_type, dept_id, status, create_by, create_time, update_by, update_time, remark) values
(901, 'TEST-CS-DB', '数据库原理-测试', 4.0, 64, '必修', '百分制', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '管理员课程管理测试'),
(902, 'TEST-CS-JAVA', 'Java程序设计-测试', 3.0, 48, '必修', '百分制', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '学生选课测试'),
(903, 'TEST-CS-DS', '数据结构-测试', 4.0, 64, '必修', '百分制', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '成绩分布测试'),
(904, 'TEST-CS-AI', '人工智能导论-测试', 2.0, 32, '选修', '百分制', 9002, '0', 'admin', sysdate(), 'admin', sysdate(), '跨学院选修测试'),
(905, 'TEST-CS-SE', '软件工程实践-测试', 2.5, 40, '实践', '等级制', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '等级制成绩测试'),
(906, 'TEST-GE-LABOR', '劳动教育-测试', 1.0, 16, '通识', '二级制', 9004, '0', 'admin', sysdate(), 'admin', sysdate(), '二级制成绩测试'),
(907, 'TEST-PE-01', '大学体育-测试', 1.0, 32, '体育', '二级制', 9004, '0', 'admin', sysdate(), 'admin', sysdate(), '学生课表与二级制测试'),
(908, 'TEST-GE-ENG', '学术英语-测试', 2.0, 32, '通识', '百分制', 9002, '0', 'admin', sysdate(), 'admin', sysdate(), '通识课程测试'),
(909, 'TEST-MATH-01', '高等数学-历史测试', 5.0, 80, '必修', '百分制', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '历史成绩测试'),
(910, 'TEST-CS-OLD', '停开课程-测试', 2.0, 32, '选修', '百分制', 9005, '1', 'admin', sysdate(), 'admin', sysdate(), '停用状态筛选测试')
on duplicate key update
  course_code = values(course_code),
  course_name = values(course_name),
  credit = values(credit),
  credit_hours = values(credit_hours),
  course_type = values(course_type),
  score_type = values(score_type),
  dept_id = values(dept_id),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_teacher(teacher_id, teacher_no, user_id, teacher_name, sex, title, dept_id, status, create_by, create_time, update_by, update_time, remark) values
(9101, 'T9001', 9101, '教师-数据库', '0', '副教授', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '测试教师：数据库课程'),
(9102, 'T9002', 9102, '教师-Java', '1', '讲师', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '测试教师：Java和英语课程'),
(9103, 'T9003', 9103, '教师-数据结构', '0', '教授', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '测试教师：成绩分布'),
(9104, 'T9004', 9104, '教师-人工智能', '1', '副教授', 9002, '0', 'admin', sysdate(), 'admin', sysdate(), '测试教师：跨学院课程'),
(9105, 'T9005', 9105, '教师-软件工程', '0', '实验师', 9001, '0', 'admin', sysdate(), 'admin', sysdate(), '测试教师：等级制课程')
on duplicate key update
  teacher_no = values(teacher_no),
  user_id = values(user_id),
  teacher_name = values(teacher_name),
  sex = values(sex),
  title = values(title),
  dept_id = values(dept_id),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_student(student_id, student_no, user_id, student_name, sex, dept_id, major, grade_year, max_credit, status, create_by, create_time, update_by, update_time, remark) values
(9201, 'S9001', 9201, '学生-优秀', '0', 9001, '计算机科学与技术', 2026, 30.0, '0', 'admin', sysdate(), 'admin', sysdate(), '成绩优秀、学分达成测试'),
(9202, 'S9002', 9202, '学生-良好', '1', 9001, '计算机科学与技术', 2026, 30.0, '0', 'admin', sysdate(), 'admin', sysdate(), '容量满员测试'),
(9203, 'S9003', 9203, '学生-补考', '0', 9001, '计算机科学与技术', 2026, 28.0, '0', 'admin', sysdate(), 'admin', sysdate(), '补考成绩测试'),
(9204, 'S9004', 9204, '学生-退课', '1', 9001, '软件工程', 2026, 24.0, '0', 'admin', sysdate(), 'admin', sysdate(), '退课状态测试'),
(9205, 'S9005', 9205, '学生-挂科', '0', 9001, '软件工程', 2026, 24.0, '0', 'admin', sysdate(), 'admin', sysdate(), '不及格成绩测试'),
(9206, 'S9006', 9206, '学生-通信', '1', 9002, '通信工程', 2026, 30.0, '0', 'admin', sysdate(), 'admin', sysdate(), '通信工程学分规则测试'),
(9207, 'S9007', 9207, '学生-跨选', '0', 9002, '通信工程', 2026, 30.0, '0', 'admin', sysdate(), 'admin', sysdate(), '跨学院选课测试'),
(9208, 'S9008', 9208, '学生-等级制', '1', 9001, '软件工程', 2026, 24.0, '0', 'admin', sysdate(), 'admin', sysdate(), '等级制成绩测试'),
(9209, 'S9009', 9209, '学生-通知', '0', 9001, '计算机科学与技术', 2026, 30.0, '0', 'admin', sysdate(), 'admin', sysdate(), '通知阅读测试'),
(9210, 'S9010', 9210, '学生-二级制', '1', 9002, '通信工程', 2026, 30.0, '0', 'admin', sysdate(), 'admin', sysdate(), '二级制成绩测试'),
(9211, 'S9011', 9211, '学生-待录入', '0', 9001, '计算机科学与技术', 2026, 30.0, '0', 'admin', sysdate(), 'admin', sysdate(), '选课后成绩待录入测试'),
(9212, 'S9012', 9212, '学生-停用', '1', 9005, '测试停用专业', 2026, 30.0, '1', 'admin', sysdate(), 'admin', sysdate(), '停用学生档案测试')
on duplicate key update
  student_no = values(student_no),
  user_id = values(user_id),
  student_name = values(student_name),
  sex = values(sex),
  dept_id = values(dept_id),
  major = values(major),
  grade_year = values(grade_year),
  max_credit = values(max_credit),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

-- =========================================================
-- 3. 教师功能测试数据：开课、课程时间申诉、成绩录入/提交/撤回、教学通知
-- =========================================================

insert into edu_open_course(open_course_id, term_id, course_id, teacher_id, classroom, time_slot, capacity, selected_count, status, create_by, create_time, update_by, update_time, remark) values
(9301, 9001, 901, 9101, '测试A101', '周一1-2节', 3, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '满员课程，测试容量控制'),
(9302, 9001, 902, 9102, '测试A102', '周一3-4节', 50, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '正常可选课程'),
(9303, 9001, 903, 9103, '测试A103', '周二1-2节', 40, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '成绩分布课程'),
(9304, 9001, 904, 9104, '测试A104', '周二3-4节', 35, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '跨学院选修课程'),
(9305, 9001, 905, 9105, '测试B201', '周三1-2节', 45, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '等级制成绩课程'),
(9306, 9001, 906, 9104, '测试B202', '周四1-2节', 100, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '二级制通识课程'),
(9307, 9001, 907, 9103, '测试操场1', '周五1-2节', 30, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '体育二级制课程'),
(9308, 9001, 908, 9102, '测试C201', '周五3-4节', 60, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '英语通识课程'),
(9309, 9003, 909, 9101, '测试D101', '周二5-6节', 60, 0, '0', 'admin', sysdate(), 'admin', sysdate(), '历史学期课程'),
(9310, 9001, 910, 9105, '测试D102', '周三5-6节', 20, 0, '1', 'admin', sysdate(), 'admin', sysdate(), '停开课程状态筛选')
on duplicate key update
  term_id = values(term_id),
  course_id = values(course_id),
  teacher_id = values(teacher_id),
  classroom = values(classroom),
  time_slot = values(time_slot),
  capacity = values(capacity),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_open_course(open_course_id, term_id, course_id, teacher_id, classroom, time_slot, capacity, selected_count, status, create_by, create_time, update_by, update_time, remark) values
(9321, 8998, 901, 9101, '历史A101', '周一1-2节', 60, 0, '0', 'test_admin', '2024-08-20 09:00:00', 'test_admin', sysdate(), '2024秋数据库原理，联动教师test_teacher01'),
(9322, 8998, 902, 9102, '历史A102', '周一3-4节', 60, 0, '0', 'test_admin', '2024-08-20 09:10:00', 'test_admin', sysdate(), '2024秋Java程序设计，联动教师test_teacher02'),
(9323, 8998, 906, 9104, '历史B201', '周四1-2节', 100, 0, '0', 'test_admin', '2024-08-20 09:20:00', 'test_admin', sysdate(), '2024秋劳动教育，二级制成绩'),
(9324, 8998, 908, 9102, '历史C201', '周五3-4节', 80, 0, '0', 'test_admin', '2024-08-20 09:30:00', 'test_admin', sysdate(), '2024秋学术英语，通识学分'),
(9331, 8999, 903, 9103, '历史A201', '周二1-2节', 60, 0, '0', 'test_admin', '2025-02-10 09:00:00', 'test_admin', sysdate(), '2025春数据结构，联动教师test_teacher03'),
(9332, 8999, 904, 9104, '历史A202', '周二3-4节', 60, 0, '0', 'test_admin', '2025-02-10 09:10:00', 'test_admin', sysdate(), '2025春人工智能导论，跨学院统计'),
(9333, 8999, 905, 9105, '历史B301', '周三1-2节', 50, 0, '0', 'test_admin', '2025-02-10 09:20:00', 'test_admin', sysdate(), '2025春软件工程实践，等级制成绩'),
(9334, 8999, 907, 9103, '历史操场1', '周五1-2节', 40, 0, '0', 'test_admin', '2025-02-10 09:30:00', 'test_admin', sysdate(), '2025春大学体育，二级制成绩'),
(9341, 9000, 901, 9101, '历史D101', '周一5-6节', 60, 0, '0', 'test_admin', '2025-08-20 09:00:00', 'test_admin', sysdate(), '2025秋数据库原理重修/提高班'),
(9342, 9000, 902, 9102, '历史D102', '周二5-6节', 60, 0, '0', 'test_admin', '2025-08-20 09:10:00', 'test_admin', sysdate(), '2025秋Java提高班'),
(9343, 9000, 903, 9103, '历史D103', '周三5-6节', 60, 0, '0', 'test_admin', '2025-08-20 09:20:00', 'test_admin', sysdate(), '2025秋数据结构提高班'),
(9344, 9000, 904, 9104, '历史D104', '周四5-6节', 60, 0, '0', 'test_admin', '2025-08-20 09:30:00', 'test_admin', sysdate(), '2025秋人工智能提高班')
on duplicate key update
  term_id = values(term_id),
  course_id = values(course_id),
  teacher_id = values(teacher_id),
  classroom = values(classroom),
  time_slot = values(time_slot),
  capacity = values(capacity),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_schedule_appeal(appeal_id, open_course_id, teacher_id, requested_time, reason, audit_status, admin_comment, processed_by, processed_time, create_by, create_time, update_by, update_time, remark) values
(9601, 9301, 9101, '周三7-8节', '测试待审核：原周一时段与学院会议冲突，申请调整。', 'PENDING', null, null, null, 'test_teacher01', sysdate(), 'test_teacher01', sysdate(), '待管理员审核'),
(9602, 9302, 9102, '周二7-8节', '测试已通过：原教室设备故障，申请调课。', 'APPROVED', '同意调整到周二7-8节，请同步通知学生。', 'test_admin', sysdate(), 'test_teacher02', sysdate(), 'test_admin', sysdate(), '审核通过样例'),
(9603, 9303, 9103, '周五7-8节', '测试已驳回：申请理由不充分。', 'REJECTED', '暂不调整，请保持原教学安排。', 'test_admin', sysdate(), 'test_teacher03', sysdate(), 'test_admin', sysdate(), '审核驳回样例'),
(9604, 9321, 9101, '周三5-6节', '2024秋历史申诉：数据库实验机房临时维护，申请调课。', 'APPROVED', '历史记录：管理员已同意并完成教室协调。', 'test_admin', '2024-10-12 15:30:00', 'test_teacher01', '2024-10-12 09:20:00', 'test_admin', sysdate(), '历史申诉：已通过'),
(9605, 9331, 9103, '周四7-8节', '2025春历史申诉：数据结构课程希望避开学院讲座。', 'REJECTED', '历史记录：讲座不影响当前课程安排，维持原课表。', 'test_admin', '2025-04-03 16:00:00', 'test_teacher03', '2025-04-03 10:10:00', 'test_admin', sysdate(), '历史申诉：已驳回'),
(9606, 9344, 9104, '周五5-6节', '2025秋历史申诉：人工智能课程申请改至GPU实验室。', 'APPROVED', '历史记录：同意调整到GPU实验室，通知已发布。', 'test_admin', '2025-10-18 11:00:00', 'test_teacher04', '2025-10-18 09:00:00', 'test_admin', sysdate(), '历史申诉：已通过')
on duplicate key update
  open_course_id = values(open_course_id),
  teacher_id = values(teacher_id),
  requested_time = values(requested_time),
  reason = values(reason),
  audit_status = values(audit_status),
  admin_comment = values(admin_comment),
  processed_by = values(processed_by),
  processed_time = values(processed_time),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_teaching_notice(notice_id, open_course_id, teacher_id, title, content, status, create_by, create_time, update_by, update_time, remark) values
(9701, 9301, 9101, '数据库原理第一次实验安排', '请学生在本周完成MySQL建表、索引和查询优化实验。', '0', 'test_teacher01', sysdate(), 'test_teacher01', sysdate(), '课程通知：已发布'),
(9702, 9302, 9102, 'Java课程作业提交提醒', '请在周五前提交面向对象编程作业，逾期系统会标记迟交。', '0', 'test_teacher02', sysdate(), 'test_teacher02', sysdate(), '课程通知：已发布'),
(9703, 9303, 9103, '数据结构期中测验通知', '期中测验覆盖线性表、树、图和排序算法。', '0', 'test_teacher03', sysdate(), 'test_teacher03', sysdate(), '课程通知：已发布'),
(9704, 9305, 9105, '软件工程实践分组名单', '本课程采用等级制评分，请各组维护项目仓库和迭代记录。', '0', 'test_teacher05', sysdate(), 'test_teacher05', sysdate(), '等级制课程通知'),
(9705, null, null, '全校选课系统压测通知', '该通知用于测试无课程绑定的全局教学通知展示。', '0', 'test_admin', sysdate(), 'test_admin', sysdate(), '全局教学通知'),
(9706, 9308, 9102, '英语课程草稿通知', '该通知用于测试未发布/停用状态筛选。', '1', 'test_teacher02', sysdate(), 'test_teacher02', sysdate(), '状态筛选样例')
on duplicate key update
  open_course_id = values(open_course_id),
  teacher_id = values(teacher_id),
  title = values(title),
  content = values(content),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_teaching_notice(notice_id, open_course_id, teacher_id, title, content, status, create_by, create_time, update_by, update_time, remark) values
(9711, 9321, 9101, '2024秋数据库原理期末成绩已发布', '历史学期成绩已提交，学生可在学分完成情况中查询。', '0', 'test_teacher01', '2025-01-10 10:00:00', 'test_teacher01', sysdate(), '历史成绩发布通知'),
(9712, 9331, 9103, '2025春数据结构课程总结', '本课程成绩已归档，可用于管理员统计分析和教师成绩分布。', '0', 'test_teacher03', '2025-06-20 10:00:00', 'test_teacher03', sysdate(), '历史课程总结通知'),
(9713, 9344, 9104, '2025秋人工智能课程分析', '课程包含跨学院选课数据，用于统计分析验证。', '0', 'test_teacher04', '2026-01-10 10:00:00', 'test_teacher04', sysdate(), '历史统计分析通知')
on duplicate key update
  open_course_id = values(open_course_id),
  teacher_id = values(teacher_id),
  title = values(title),
  content = values(content),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

-- =========================================================
-- 4. 学生功能测试数据：选课、退课、成绩查询、学分完成情况
-- =========================================================

insert into edu_selection(selection_id, student_id, open_course_id, course_id, term_id, select_time, status, create_by, create_time, update_by, update_time, remark) values
(9401, 9201, 9301, 901, 9001, sysdate(), '0', 'test_student01', sysdate(), 'test_student01', sysdate(), '正常选课：满员课程第1人'),
(9402, 9202, 9301, 901, 9001, sysdate(), '0', 'test_student02', sysdate(), 'test_student02', sysdate(), '正常选课：满员课程第2人'),
(9403, 9203, 9301, 901, 9001, sysdate(), '0', 'test_student03', sysdate(), 'test_student03', sysdate(), '正常选课：满员课程第3人'),
(9404, 9201, 9302, 902, 9001, sysdate(), '0', 'test_student01', sysdate(), 'test_student01', sysdate(), '正常选课：Java课程'),
(9405, 9202, 9302, 902, 9001, sysdate(), '0', 'test_student02', sysdate(), 'test_student02', sysdate(), '正常选课：Java课程'),
(9406, 9211, 9302, 902, 9001, sysdate(), '0', 'test_student11', sysdate(), 'test_student11', sysdate(), '待录入成绩样例'),
(9407, 9203, 9303, 903, 9001, sysdate(), '0', 'test_student03', sysdate(), 'test_student03', sysdate(), '正常选课：数据结构'),
(9408, 9204, 9303, 903, 9001, sysdate(), '1', 'test_student04', sysdate(), 'test_student04', sysdate(), '退课记录：不计入已选人数'),
(9409, 9205, 9303, 903, 9001, sysdate(), '0', 'test_student05', sysdate(), 'test_student05', sysdate(), '挂科成绩样例'),
(9410, 9204, 9304, 904, 9001, sysdate(), '0', 'test_student04', sysdate(), 'test_student04', sysdate(), '退课后改选其他课程'),
(9411, 9206, 9304, 904, 9001, sysdate(), '0', 'test_student06', sysdate(), 'test_student06', sysdate(), '通信学院学生跨选AI'),
(9412, 9207, 9304, 904, 9001, sysdate(), '0', 'test_student07', sysdate(), 'test_student07', sysdate(), '跨学院选课'),
(9413, 9208, 9305, 905, 9001, sysdate(), '0', 'test_student08', sysdate(), 'test_student08', sysdate(), '等级制成绩：优'),
(9414, 9209, 9305, 905, 9001, sysdate(), '0', 'test_student09', sysdate(), 'test_student09', sysdate(), '等级制成绩：良'),
(9415, 9201, 9306, 906, 9001, sysdate(), '0', 'test_student01', sysdate(), 'test_student01', sysdate(), '二级制成绩：未通过'),
(9416, 9210, 9306, 906, 9001, sysdate(), '0', 'test_student10', sysdate(), 'test_student10', sysdate(), '二级制成绩：通过'),
(9417, 9202, 9307, 907, 9001, sysdate(), '0', 'test_student02', sysdate(), 'test_student02', sysdate(), '体育二级制课程'),
(9418, 9208, 9307, 907, 9001, sysdate(), '0', 'test_student08', sysdate(), 'test_student08', sysdate(), '体育二级制课程'),
(9419, 9203, 9308, 908, 9001, sysdate(), '0', 'test_student03', sysdate(), 'test_student03', sysdate(), '英语通识课程'),
(9420, 9209, 9308, 908, 9001, sysdate(), '0', 'test_student09', sysdate(), 'test_student09', sysdate(), '英语通识课程'),
(9421, 9201, 9309, 909, 9003, '2026-03-10 09:00:00', '0', 'test_student01', '2026-03-10 09:00:00', 'test_student01', sysdate(), '历史学期成绩'),
(9422, 9202, 9309, 909, 9003, '2026-03-10 09:05:00', '0', 'test_student02', '2026-03-10 09:05:00', 'test_student02', sysdate(), '历史学期成绩')
on duplicate key update
  student_id = values(student_id),
  open_course_id = values(open_course_id),
  course_id = values(course_id),
  term_id = values(term_id),
  select_time = values(select_time),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_selection(selection_id, student_id, open_course_id, course_id, term_id, select_time, status, create_by, create_time, update_by, update_time, remark) values
(9431, 9201, 9321, 901, 8998, '2024-09-05 08:00:00', '0', 'test_student01', '2024-09-05 08:00:00', 'test_student01', sysdate(), '2024秋历史选课：数据库'),
(9432, 9202, 9321, 901, 8998, '2024-09-05 08:01:00', '0', 'test_student02', '2024-09-05 08:01:00', 'test_student02', sysdate(), '2024秋历史选课：数据库'),
(9433, 9203, 9321, 901, 8998, '2024-09-05 08:02:00', '0', 'test_student03', '2024-09-05 08:02:00', 'test_student03', sysdate(), '2024秋历史选课：数据库'),
(9434, 9204, 9321, 901, 8998, '2024-09-05 08:03:00', '0', 'test_student04', '2024-09-05 08:03:00', 'test_student04', sysdate(), '2024秋历史选课：数据库'),
(9435, 9201, 9322, 902, 8998, '2024-09-05 08:10:00', '0', 'test_student01', '2024-09-05 08:10:00', 'test_student01', sysdate(), '2024秋历史选课：Java'),
(9436, 9202, 9322, 902, 8998, '2024-09-05 08:11:00', '0', 'test_student02', '2024-09-05 08:11:00', 'test_student02', sysdate(), '2024秋历史选课：Java'),
(9437, 9205, 9322, 902, 8998, '2024-09-05 08:12:00', '0', 'test_student05', '2024-09-05 08:12:00', 'test_student05', sysdate(), '2024秋历史选课：Java'),
(9438, 9206, 9323, 906, 8998, '2024-09-05 08:20:00', '0', 'test_student06', '2024-09-05 08:20:00', 'test_student06', sysdate(), '2024秋历史选课：劳动教育'),
(9439, 9207, 9323, 906, 8998, '2024-09-05 08:21:00', '0', 'test_student07', '2024-09-05 08:21:00', 'test_student07', sysdate(), '2024秋历史选课：劳动教育'),
(9440, 9201, 9324, 908, 8998, '2024-09-05 08:30:00', '0', 'test_student01', '2024-09-05 08:30:00', 'test_student01', sysdate(), '2024秋历史选课：学术英语'),
(9441, 9209, 9324, 908, 8998, '2024-09-05 08:31:00', '0', 'test_student09', '2024-09-05 08:31:00', 'test_student09', sysdate(), '2024秋历史选课：学术英语'),
(9442, 9210, 9324, 908, 8998, '2024-09-05 08:32:00', '0', 'test_student10', '2024-09-05 08:32:00', 'test_student10', sysdate(), '2024秋历史选课：学术英语'),
(9443, 9201, 9331, 903, 8999, '2025-02-25 08:00:00', '0', 'test_student01', '2025-02-25 08:00:00', 'test_student01', sysdate(), '2025春历史选课：数据结构'),
(9444, 9202, 9331, 903, 8999, '2025-02-25 08:01:00', '0', 'test_student02', '2025-02-25 08:01:00', 'test_student02', sysdate(), '2025春历史选课：数据结构'),
(9445, 9203, 9331, 903, 8999, '2025-02-25 08:02:00', '0', 'test_student03', '2025-02-25 08:02:00', 'test_student03', sysdate(), '2025春历史选课：数据结构'),
(9446, 9205, 9331, 903, 8999, '2025-02-25 08:03:00', '0', 'test_student05', '2025-02-25 08:03:00', 'test_student05', sysdate(), '2025春历史选课：数据结构'),
(9447, 9206, 9332, 904, 8999, '2025-02-25 08:10:00', '0', 'test_student06', '2025-02-25 08:10:00', 'test_student06', sysdate(), '2025春历史选课：AI'),
(9448, 9207, 9332, 904, 8999, '2025-02-25 08:11:00', '0', 'test_student07', '2025-02-25 08:11:00', 'test_student07', sysdate(), '2025春历史选课：AI'),
(9449, 9208, 9333, 905, 8999, '2025-02-25 08:20:00', '0', 'test_student08', '2025-02-25 08:20:00', 'test_student08', sysdate(), '2025春历史选课：软件工程实践'),
(9450, 9209, 9333, 905, 8999, '2025-02-25 08:21:00', '0', 'test_student09', '2025-02-25 08:21:00', 'test_student09', sysdate(), '2025春历史选课：软件工程实践'),
(9451, 9202, 9334, 907, 8999, '2025-02-25 08:30:00', '0', 'test_student02', '2025-02-25 08:30:00', 'test_student02', sysdate(), '2025春历史选课：体育'),
(9452, 9210, 9334, 907, 8999, '2025-02-25 08:31:00', '0', 'test_student10', '2025-02-25 08:31:00', 'test_student10', sysdate(), '2025春历史选课：体育'),
(9453, 9201, 9341, 901, 9000, '2025-09-05 08:00:00', '0', 'test_student01', '2025-09-05 08:00:00', 'test_student01', sysdate(), '2025秋历史选课：数据库提高'),
(9454, 9202, 9341, 901, 9000, '2025-09-05 08:01:00', '0', 'test_student02', '2025-09-05 08:01:00', 'test_student02', sysdate(), '2025秋历史选课：数据库提高'),
(9455, 9203, 9341, 901, 9000, '2025-09-05 08:02:00', '0', 'test_student03', '2025-09-05 08:02:00', 'test_student03', sysdate(), '2025秋历史选课：数据库提高'),
(9456, 9204, 9341, 901, 9000, '2025-09-05 08:03:00', '0', 'test_student04', '2025-09-05 08:03:00', 'test_student04', sysdate(), '2025秋历史选课：数据库提高'),
(9457, 9205, 9341, 901, 9000, '2025-09-05 08:04:00', '0', 'test_student05', '2025-09-05 08:04:00', 'test_student05', sysdate(), '2025秋历史选课：数据库提高'),
(9458, 9201, 9342, 902, 9000, '2025-09-05 08:10:00', '0', 'test_student01', '2025-09-05 08:10:00', 'test_student01', sysdate(), '2025秋历史选课：Java提高'),
(9459, 9202, 9342, 902, 9000, '2025-09-05 08:11:00', '0', 'test_student02', '2025-09-05 08:11:00', 'test_student02', sysdate(), '2025秋历史选课：Java提高'),
(9460, 9203, 9342, 902, 9000, '2025-09-05 08:12:00', '0', 'test_student03', '2025-09-05 08:12:00', 'test_student03', sysdate(), '2025秋历史选课：Java提高'),
(9461, 9206, 9344, 904, 9000, '2025-09-05 08:20:00', '0', 'test_student06', '2025-09-05 08:20:00', 'test_student06', sysdate(), '2025秋历史选课：AI提高'),
(9462, 9207, 9344, 904, 9000, '2025-09-05 08:21:00', '0', 'test_student07', '2025-09-05 08:21:00', 'test_student07', sysdate(), '2025秋历史选课：AI提高'),
(9463, 9208, 9343, 903, 9000, '2025-09-05 08:30:00', '0', 'test_student08', '2025-09-05 08:30:00', 'test_student08', sysdate(), '2025秋历史选课：数据结构提高'),
(9464, 9209, 9343, 903, 9000, '2025-09-05 08:31:00', '0', 'test_student09', '2025-09-05 08:31:00', 'test_student09', sysdate(), '2025秋历史选课：数据结构提高')
on duplicate key update
  student_id = values(student_id),
  open_course_id = values(open_course_id),
  course_id = values(course_id),
  term_id = values(term_id),
  select_time = values(select_time),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_grade(grade_id, selection_id, usual_score, final_score, makeup_score, score_type, grade_level, grade_mark, is_submitted, create_by, create_time, update_by, update_time, remark) values
(9501, 9401, 95.00, 94.00, null, '百分制', null, '正常', '1', 'test_teacher01', sysdate(), 'test_teacher01', sysdate(), '优秀成绩，提交后学生可查'),
(9502, 9402, 86.00, 84.00, null, '百分制', null, '正常', '1', 'test_teacher01', sysdate(), 'test_teacher01', sysdate(), '良好成绩'),
(9503, 9403, 45.00, 52.00, 68.00, '百分制', null, '补考', '1', 'test_teacher01', sysdate(), 'test_teacher01', sysdate(), '补考通过成绩'),
(9504, 9404, 90.00, 88.00, null, '百分制', null, '正常', '1', 'test_teacher02', sysdate(), 'test_teacher02', sysdate(), 'Java课程优秀成绩'),
(9505, 9405, 78.00, 80.00, null, '百分制', null, '正常', '0', 'test_teacher02', sysdate(), 'test_teacher02', sysdate(), '未提交成绩，可测试提交按钮'),
(9506, 9407, 72.00, 75.00, null, '百分制', null, '正常', '1', 'test_teacher03', sysdate(), 'test_teacher03', sysdate(), '数据结构中等成绩'),
(9507, 9409, 50.00, 55.00, null, '百分制', null, '正常', '1', 'test_teacher03', sysdate(), 'test_teacher03', sysdate(), '不及格成绩'),
(9508, 9410, 88.00, 90.00, null, '百分制', null, '正常', '0', 'test_teacher04', sysdate(), 'test_teacher04', sysdate(), '未提交，可测试撤回/提交状态'),
(9509, 9411, 92.00, 96.00, null, '百分制', null, '正常', '1', 'test_teacher04', sysdate(), 'test_teacher04', sysdate(), '通信学生跨选高分'),
(9510, 9412, 81.00, 82.00, null, '百分制', null, '正常', '1', 'test_teacher04', sysdate(), 'test_teacher04', sysdate(), '跨学院选课成绩'),
(9511, 9413, null, null, null, '等级制', '优', '正常', '1', 'test_teacher05', sysdate(), 'test_teacher05', sysdate(), '等级制优秀'),
(9512, 9414, null, null, null, '等级制', '良', '正常', '1', 'test_teacher05', sysdate(), 'test_teacher05', sysdate(), '等级制良好'),
(9513, 9415, 50.00, 50.00, null, '二级制', 'L', '正常', '1', 'test_teacher04', sysdate(), 'test_teacher04', sysdate(), '二级制未通过'),
(9514, 9416, 80.00, 82.00, null, '二级制', 'P', '正常', '1', 'test_teacher04', sysdate(), 'test_teacher04', sysdate(), '二级制通过'),
(9515, 9417, 85.00, 85.00, null, '二级制', 'P', '正常', '1', 'test_teacher03', sysdate(), 'test_teacher03', sysdate(), '体育通过'),
(9516, 9419, 76.00, 78.00, null, '百分制', null, '正常', '1', 'test_teacher02', sysdate(), 'test_teacher02', sysdate(), '英语通识成绩'),
(9517, 9421, 89.00, 91.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-06-18 10:00:00', 'test_teacher01', sysdate(), '历史学期成绩'),
(9518, 9422, 70.00, 74.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-06-18 10:00:00', 'test_teacher01', sysdate(), '历史学期成绩')
on duplicate key update
  selection_id = values(selection_id),
  usual_score = values(usual_score),
  final_score = values(final_score),
  makeup_score = values(makeup_score),
  score_type = values(score_type),
  grade_level = values(grade_level),
  grade_mark = values(grade_mark),
  is_submitted = values(is_submitted),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_grade(grade_id, selection_id, usual_score, final_score, makeup_score, score_type, grade_level, grade_mark, is_submitted, create_by, create_time, update_by, update_time, remark) values
(9531, 9431, 96.00, 95.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2025-01-10 09:00:00', 'test_teacher01', sysdate(), '2024秋数据库：优秀'),
(9532, 9432, 82.00, 86.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2025-01-10 09:01:00', 'test_teacher01', sysdate(), '2024秋数据库：良好'),
(9533, 9433, 55.00, 58.00, 66.00, '百分制', null, '补考', '1', 'test_teacher01', '2025-01-10 09:02:00', 'test_teacher01', sysdate(), '2024秋数据库：补考通过'),
(9534, 9434, 72.00, 70.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2025-01-10 09:03:00', 'test_teacher01', sysdate(), '2024秋数据库：中等'),
(9535, 9435, 91.00, 92.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 09:10:00', 'test_teacher02', sysdate(), '2024秋Java：优秀'),
(9536, 9436, 79.00, 81.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 09:11:00', 'test_teacher02', sysdate(), '2024秋Java：良好'),
(9537, 9437, 44.00, 48.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 09:12:00', 'test_teacher02', sysdate(), '2024秋Java：不及格'),
(9538, 9438, 80.00, 82.00, null, '二级制', 'P', '正常', '1', 'test_teacher04', '2025-01-10 09:20:00', 'test_teacher04', sysdate(), '2024秋劳动教育：通过'),
(9539, 9439, 58.00, 55.00, 65.00, '二级制', 'P', '补考', '1', 'test_teacher04', '2025-01-10 09:21:00', 'test_teacher04', sysdate(), '2024秋劳动教育：补考通过'),
(9540, 9440, 88.00, 90.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 09:30:00', 'test_teacher02', sysdate(), '2024秋英语：优秀'),
(9541, 9441, 76.00, 78.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 09:31:00', 'test_teacher02', sysdate(), '2024秋英语：中等'),
(9542, 9442, 63.00, 61.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 09:32:00', 'test_teacher02', sysdate(), '2024秋英语：及格'),
(9543, 9443, 90.00, 91.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2025-06-20 09:00:00', 'test_teacher03', sysdate(), '2025春数据结构：优秀'),
(9544, 9444, 84.00, 83.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2025-06-20 09:01:00', 'test_teacher03', sysdate(), '2025春数据结构：良好'),
(9545, 9445, 70.00, 68.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2025-06-20 09:02:00', 'test_teacher03', sysdate(), '2025春数据结构：及格'),
(9546, 9446, 51.00, 52.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2025-06-20 09:03:00', 'test_teacher03', sysdate(), '2025春数据结构：不及格'),
(9547, 9447, 85.00, 88.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2025-06-20 09:10:00', 'test_teacher04', sysdate(), '2025春AI：良好'),
(9548, 9448, 91.00, 90.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2025-06-20 09:11:00', 'test_teacher04', sysdate(), '2025春AI：优秀'),
(9549, 9449, null, null, null, '等级制', '优', '正常', '1', 'test_teacher05', '2025-06-20 09:20:00', 'test_teacher05', sysdate(), '2025春软件工程实践：优'),
(9550, 9450, null, null, null, '等级制', '中', '正常', '1', 'test_teacher05', '2025-06-20 09:21:00', 'test_teacher05', sysdate(), '2025春软件工程实践：中'),
(9551, 9451, 85.00, 86.00, null, '二级制', 'P', '正常', '1', 'test_teacher03', '2025-06-20 09:30:00', 'test_teacher03', sysdate(), '2025春体育：通过'),
(9552, 9452, 50.00, 52.00, null, '二级制', 'L', '正常', '1', 'test_teacher03', '2025-06-20 09:31:00', 'test_teacher03', sysdate(), '2025春体育：未通过'),
(9553, 9453, 93.00, 94.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-01-10 09:00:00', 'test_teacher01', sysdate(), '2025秋数据库：优秀'),
(9554, 9454, 78.00, 80.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-01-10 09:01:00', 'test_teacher01', sysdate(), '2025秋数据库：良好'),
(9555, 9455, 65.00, 62.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-01-10 09:02:00', 'test_teacher01', sysdate(), '2025秋数据库：及格'),
(9556, 9456, 86.00, 87.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-01-10 09:03:00', 'test_teacher01', sysdate(), '2025秋数据库：良好'),
(9557, 9457, 40.00, 45.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-01-10 09:04:00', 'test_teacher01', sysdate(), '2025秋数据库：不及格'),
(9558, 9458, 92.00, 91.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2026-01-10 09:10:00', 'test_teacher02', sysdate(), '2025秋Java：优秀'),
(9559, 9459, 82.00, 84.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2026-01-10 09:11:00', 'test_teacher02', sysdate(), '2025秋Java：良好'),
(9560, 9460, 70.00, 72.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2026-01-10 09:12:00', 'test_teacher02', sysdate(), '2025秋Java：中等'),
(9561, 9461, 88.00, 89.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2026-01-10 09:20:00', 'test_teacher04', sysdate(), '2025秋AI：良好'),
(9562, 9462, 94.00, 95.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2026-01-10 09:21:00', 'test_teacher04', sysdate(), '2025秋AI：优秀'),
(9563, 9463, 83.00, 84.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2026-01-10 09:30:00', 'test_teacher03', sysdate(), '2025秋数据结构：良好'),
(9564, 9464, 74.00, 76.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2026-01-10 09:31:00', 'test_teacher03', sysdate(), '2025秋数据结构：中等')
on duplicate key update
  selection_id = values(selection_id),
  usual_score = values(usual_score),
  final_score = values(final_score),
  makeup_score = values(makeup_score),
  score_type = values(score_type),
  grade_level = values(grade_level),
  grade_mark = values(grade_mark),
  is_submitted = values(is_submitted),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

-- =========================================================
-- 5. 原始演示学生账号联动数据：1101-1107
--    重点解决 1102 / 刘晓明 登录后学分、成绩、通知、统计为空的问题。
-- =========================================================

insert into edu_selection(selection_id, student_id, open_course_id, course_id, term_id, select_time, status, create_by, create_time, update_by, update_time, remark) values
(9471, 2, 9321, 901, 8998, '2024-09-05 09:00:00', '0', '1102', '2024-09-05 09:00:00', '1102', sysdate(), '刘晓明历史选课：2024秋数据库'),
(9472, 2, 9322, 902, 8998, '2024-09-05 09:05:00', '0', '1102', '2024-09-05 09:05:00', '1102', sysdate(), '刘晓明历史选课：2024秋Java'),
(9473, 2, 9324, 908, 8998, '2024-09-05 09:10:00', '0', '1102', '2024-09-05 09:10:00', '1102', sysdate(), '刘晓明历史选课：2024秋英语通识'),
(9474, 2, 9331, 903, 8999, '2025-02-25 09:00:00', '0', '1102', '2025-02-25 09:00:00', '1102', sysdate(), '刘晓明历史选课：2025春数据结构'),
(9475, 2, 9332, 904, 8999, '2025-02-25 09:05:00', '0', '1102', '2025-02-25 09:05:00', '1102', sysdate(), '刘晓明历史选课：2025春人工智能'),
(9476, 2, 9333, 905, 8999, '2025-02-25 09:10:00', '0', '1102', '2025-02-25 09:10:00', '1102', sysdate(), '刘晓明历史选课：2025春软件工程实践'),
(9477, 2, 9341, 901, 9000, '2025-09-05 09:00:00', '0', '1102', '2025-09-05 09:00:00', '1102', sysdate(), '刘晓明历史选课：2025秋数据库提高'),
(9478, 2, 9342, 902, 9000, '2025-09-05 09:05:00', '0', '1102', '2025-09-05 09:05:00', '1102', sysdate(), '刘晓明历史选课：2025秋Java提高'),
(9479, 2, 9302, 902, 9001, sysdate(), '0', '1102', sysdate(), '1102', sysdate(), '刘晓明当前学期选课：Java程序设计'),
(9480, 2, 9305, 905, 9001, sysdate(), '0', '1102', sysdate(), '1102', sysdate(), '刘晓明当前学期选课：软件工程实践'),
(9481, 1, 9321, 901, 8998, '2024-09-05 09:20:00', '0', '1101', '2024-09-05 09:20:00', '1101', sysdate(), '李明历史选课：数据库'),
(9482, 1, 9331, 903, 8999, '2025-02-25 09:20:00', '0', '1101', '2025-02-25 09:20:00', '1101', sysdate(), '李明历史选课：数据结构'),
(9483, 3, 9322, 902, 8998, '2024-09-05 09:25:00', '0', '1103', '2024-09-05 09:25:00', '1103', sysdate(), '张颖历史选课：Java'),
(9484, 3, 9332, 904, 8999, '2025-02-25 09:25:00', '0', '1103', '2025-02-25 09:25:00', '1103', sysdate(), '张颖历史选课：人工智能'),
(9485, 4, 9341, 901, 9000, '2025-09-05 09:20:00', '0', '1104', '2025-09-05 09:20:00', '1104', sysdate(), '刘晶晶历史选课：数据库'),
(9486, 5, 9342, 902, 9000, '2025-09-05 09:25:00', '0', '1105', '2025-09-05 09:25:00', '1105', sysdate(), '刘成刚历史选课：Java'),
(9487, 6, 9332, 904, 8999, '2025-02-25 09:30:00', '0', '1106', '2025-02-25 09:30:00', '1106', sysdate(), '李二丽历史选课：人工智能'),
(9488, 7, 9344, 904, 9000, '2025-09-05 09:30:00', '0', '1107', '2025-09-05 09:30:00', '1107', sysdate(), '张晓峰历史选课：人工智能提高')
on duplicate key update
  student_id = values(student_id),
  open_course_id = values(open_course_id),
  course_id = values(course_id),
  term_id = values(term_id),
  select_time = values(select_time),
  status = values(status),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_grade(grade_id, selection_id, usual_score, final_score, makeup_score, score_type, grade_level, grade_mark, is_submitted, create_by, create_time, update_by, update_time, remark) values
(9571, 9471, 86.00, 88.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2025-01-10 10:00:00', 'test_teacher01', sysdate(), '刘晓明2024秋数据库成绩'),
(9572, 9472, 90.00, 92.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 10:05:00', 'test_teacher02', sysdate(), '刘晓明2024秋Java成绩'),
(9573, 9473, 80.00, 82.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 10:10:00', 'test_teacher02', sysdate(), '刘晓明2024秋英语通识成绩'),
(9574, 9474, 76.00, 78.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2025-06-20 10:00:00', 'test_teacher03', sysdate(), '刘晓明2025春数据结构成绩'),
(9575, 9475, 88.00, 90.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2025-06-20 10:05:00', 'test_teacher04', sysdate(), '刘晓明2025春人工智能成绩'),
(9576, 9476, null, null, null, '等级制', '良', '正常', '1', 'test_teacher05', '2025-06-20 10:10:00', 'test_teacher05', sysdate(), '刘晓明2025春软件工程实践等级制成绩'),
(9577, 9477, 83.00, 85.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-01-10 10:00:00', 'test_teacher01', sysdate(), '刘晓明2025秋数据库提高成绩'),
(9578, 9478, 78.00, 80.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2026-01-10 10:05:00', 'test_teacher02', sysdate(), '刘晓明2025秋Java提高成绩'),
(9579, 9479, 92.00, 90.00, null, '百分制', null, '正常', '1', 'test_teacher02', sysdate(), 'test_teacher02', sysdate(), '刘晓明当前学期Java成绩'),
(9580, 9480, null, null, null, '等级制', '优', '正常', '1', 'test_teacher05', sysdate(), 'test_teacher05', sysdate(), '刘晓明当前学期软件工程实践等级制成绩'),
(9581, 9481, 88.00, 86.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2025-01-10 10:20:00', 'test_teacher01', sysdate(), '李明历史数据库成绩'),
(9582, 9482, 82.00, 84.00, null, '百分制', null, '正常', '1', 'test_teacher03', '2025-06-20 10:20:00', 'test_teacher03', sysdate(), '李明历史数据结构成绩'),
(9583, 9483, 74.00, 76.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2025-01-10 10:25:00', 'test_teacher02', sysdate(), '张颖历史Java成绩'),
(9584, 9484, 92.00, 91.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2025-06-20 10:25:00', 'test_teacher04', sysdate(), '张颖历史人工智能成绩'),
(9585, 9485, 79.00, 81.00, null, '百分制', null, '正常', '1', 'test_teacher01', '2026-01-10 10:20:00', 'test_teacher01', sysdate(), '刘晶晶历史数据库成绩'),
(9586, 9486, 48.00, 52.00, null, '百分制', null, '正常', '1', 'test_teacher02', '2026-01-10 10:25:00', 'test_teacher02', sysdate(), '刘成刚历史Java不及格成绩'),
(9587, 9487, 86.00, 88.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2025-06-20 10:30:00', 'test_teacher04', sysdate(), '李二丽历史人工智能成绩'),
(9588, 9488, 90.00, 92.00, null, '百分制', null, '正常', '1', 'test_teacher04', '2026-01-10 10:30:00', 'test_teacher04', sysdate(), '张晓峰历史人工智能提高成绩')
on duplicate key update
  selection_id = values(selection_id),
  usual_score = values(usual_score),
  final_score = values(final_score),
  makeup_score = values(makeup_score),
  score_type = values(score_type),
  grade_level = values(grade_level),
  grade_mark = values(grade_mark),
  is_submitted = values(is_submitted),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

insert into edu_credit_rule(rule_id, dept_id, major, course_type, required_credit, create_by, create_time, update_by, update_time, remark) values
(9801, 9001, '计算机科学与技术', '必修', 88.0, 'admin', sysdate(), 'admin', sysdate(), '管理员学分规则测试'),
(9802, 9001, '计算机科学与技术', '选修', 20.0, 'admin', sysdate(), 'admin', sysdate(), '选修学分规则'),
(9803, 9001, '计算机科学与技术', '通识', 12.0, 'admin', sysdate(), 'admin', sysdate(), '通识学分规则'),
(9804, 9001, '软件工程', '必修', 84.0, 'admin', sysdate(), 'admin', sysdate(), '软件工程必修规则'),
(9805, 9001, '软件工程', '实践', 16.0, 'admin', sysdate(), 'admin', sysdate(), '软件工程实践规则'),
(9806, 9002, '通信工程', '必修', 80.0, 'admin', sysdate(), 'admin', sysdate(), '通信工程必修规则'),
(9807, 9002, '通信工程', '选修', 18.0, 'admin', sysdate(), 'admin', sysdate(), '通信工程选修规则'),
(9808, 9002, '通信工程', '通识', 12.0, 'admin', sysdate(), 'admin', sysdate(), '通信工程通识规则'),
(9809, 101, '计算机科学与技术', '通识', 12.0, 'admin', sysdate(), 'admin', sysdate(), '原始学生账号通识学分规则'),
(9810, 101, '计算机科学与技术', '实践', 8.0, 'admin', sysdate(), 'admin', sysdate(), '原始学生账号实践学分规则')
on duplicate key update
  dept_id = values(dept_id),
  major = values(major),
  course_type = values(course_type),
  required_credit = values(required_credit),
  update_by = values(update_by),
  update_time = values(update_time),
  remark = values(remark);

-- 触发器会维护 selected_count；这里再按测试数据范围校准一次，保证重复导入后人数准确。
update edu_open_course oc
left join (
  select open_course_id, count(*) as active_count
    from edu_selection
   where status = '0'
     and (open_course_id between 9301 and 9310 or open_course_id between 9321 and 9344)
   group by open_course_id
) s on s.open_course_id = oc.open_course_id
set oc.selected_count = coalesce(s.active_count, 0),
    oc.update_by = 'admin',
    oc.update_time = sysdate()
where oc.open_course_id between 9301 and 9310
   or oc.open_course_id between 9321 and 9344;

commit;

-- 导入后快速核对
select 'sys_user_test' as item, count(*) as total from sys_user where user_id between 9001 and 9212
union all select 'edu_teacher_test', count(*) from edu_teacher where teacher_id between 9101 and 9105
union all select 'edu_student_test', count(*) from edu_student where student_id between 9201 and 9212
union all select 'edu_open_course_test', count(*) from edu_open_course where open_course_id between 9301 and 9310
union all select 'edu_history_term_test', count(*) from edu_term where term_id between 8998 and 9000
union all select 'edu_history_open_course_test', count(*) from edu_open_course where open_course_id between 9321 and 9344
union all select 'edu_selection_test', count(*) from edu_selection where selection_id between 9401 and 9488
union all select 'edu_grade_test', count(*) from edu_grade where grade_id between 9501 and 9588
union all select 'edu_appeal_test', count(*) from edu_schedule_appeal where appeal_id between 9601 and 9606
union all select 'edu_notice_test', count(*) from edu_teaching_notice where notice_id between 9701 and 9713
union all select 'edu_credit_rule_test', count(*) from edu_credit_rule where rule_id between 9801 and 9810
union all select 'sys_job_log_test', count(*) from sys_job_log where job_log_id between 9001 and 9003
union all select 'gen_table_test', count(*) from gen_table where table_id between 9001 and 9002
union all select 'gen_table_column_test', count(*) from gen_table_column where column_id between 900101 and 900205;

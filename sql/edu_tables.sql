-- 教务业务表、触发器、存储过程

drop table if exists edu_teaching_notice;
drop table if exists edu_schedule_appeal;
drop table if exists edu_credit_rule;
drop table if exists edu_grade;
drop table if exists edu_selection;
drop table if exists edu_open_course;
drop table if exists edu_student;
drop table if exists edu_teacher;
drop table if exists edu_course;
drop table if exists edu_term;

create table edu_term (
  term_id bigint not null auto_increment comment '学期ID',
  term_name varchar(64) not null comment '学期名称',
  start_date date comment '开始日期',
  end_date date comment '结束日期',
  is_current char(1) default '0' comment '当前学期',
  selection_open char(1) default '0' comment '选课开放',
  status char(1) default '0' comment '状态',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (term_id)
) engine=innodb comment='学期';

create table edu_course (
  course_id bigint not null auto_increment,
  course_code varchar(32) not null,
  course_name varchar(100) not null,
  credit decimal(4,1) not null,
  credit_hours int,
  course_type varchar(32),
  score_type varchar(32) default '百分制',
  dept_id bigint,
  status char(1) default '0',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (course_id),
  unique key uk_edu_course_code (course_code)
) engine=innodb comment='课程';

create table edu_teacher (
  teacher_id bigint not null auto_increment,
  teacher_no varchar(32) not null,
  user_id bigint not null,
  teacher_name varchar(50) not null,
  sex char(1),
  title varchar(50),
  dept_id bigint,
  status char(1) default '0',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (teacher_id),
  unique key uk_edu_teacher_no (teacher_no),
  unique key uk_edu_teacher_user (user_id)
) engine=innodb comment='教师档案';

create table edu_student (
  student_id bigint not null auto_increment,
  student_no varchar(32) not null,
  user_id bigint not null,
  student_name varchar(50) not null,
  sex char(1),
  dept_id bigint,
  major varchar(100),
  grade_year int,
  max_credit decimal(5,1) default 30.0,
  status char(1) default '0',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (student_id),
  unique key uk_edu_student_no (student_no),
  unique key uk_edu_student_user (user_id)
) engine=innodb comment='学生档案';

create table edu_open_course (
  open_course_id bigint not null auto_increment,
  term_id bigint not null,
  course_id bigint not null,
  teacher_id bigint not null,
  classroom varchar(64),
  time_slot varchar(64),
  capacity int not null,
  selected_count int default 0,
  status char(1) default '0',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (open_course_id),
  unique key uk_term_classroom_time (term_id, classroom, time_slot),
  unique key uk_term_teacher_time (term_id, teacher_id, time_slot)
) engine=innodb comment='开课计划';

create table edu_selection (
  selection_id bigint not null auto_increment,
  student_id bigint not null,
  open_course_id bigint not null,
  course_id bigint not null,
  term_id bigint not null,
  select_time datetime,
  status char(1) default '0',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (selection_id),
  unique key uk_student_course_term (student_id, course_id, term_id)
) engine=innodb comment='选课记录';

create table edu_grade (
  grade_id bigint not null auto_increment,
  selection_id bigint not null,
  usual_score decimal(5,2),
  final_score decimal(5,2),
  total_score decimal(5,2),
  makeup_score decimal(5,2),
  effective_score decimal(5,2),
  grade_level varchar(32),
  grade_point decimal(3,2),
  score_type varchar(32),
  grade_mark varchar(10),
  is_submitted char(1) default '0',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (grade_id),
  unique key uk_grade_selection (selection_id)
) engine=innodb comment='成绩';

create table edu_credit_rule (
  rule_id bigint not null auto_increment,
  dept_id bigint,
  major varchar(100),
  course_type varchar(32),
  required_credit decimal(6,1),
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (rule_id)
) engine=innodb comment='学分规则';

create table edu_schedule_appeal (
  appeal_id bigint not null auto_increment,
  open_course_id bigint not null,
  teacher_id bigint not null,
  requested_time varchar(64),
  reason text,
  audit_status varchar(20) default 'PENDING',
  admin_comment text,
  processed_by varchar(64),
  processed_time datetime,
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (appeal_id)
) engine=innodb comment='课程时间申诉';

create table edu_teaching_notice (
  notice_id bigint not null auto_increment,
  open_course_id bigint null,
  teacher_id bigint null,
  title varchar(100) not null,
  content text,
  status char(1) default '0',
  create_by varchar(64) default '',
  create_time datetime,
  update_by varchar(64) default '',
  update_time datetime,
  remark varchar(500),
  primary key (notice_id)
) engine=innodb comment='教学通知';

drop trigger if exists trg_edu_selection_after_insert;
drop trigger if exists trg_edu_selection_after_update;
drop trigger if exists trg_edu_grade_before_insert;
drop trigger if exists trg_edu_grade_before_update;

delimiter //
drop procedure if exists proc_calc_grade//
create procedure proc_calc_grade(
  in p_usual decimal(5,2),
  in p_final decimal(5,2),
  in p_makeup decimal(5,2),
  in p_score_type varchar(32),
  in p_input_level varchar(32),
  out o_total decimal(5,2),
  out o_effective decimal(5,2),
  out o_level varchar(32),
  out o_point decimal(3,2)
)
begin
  set o_total = round(coalesce(p_usual, 0) * 0.3 + coalesce(p_final, 0) * 0.7, 2);
  set o_effective = greatest(o_total, coalesce(p_makeup, o_total));
  set o_level = p_input_level;
  set o_point = null;

  if p_score_type = '百分制' then
    if o_effective >= 90 then set o_level = 'A'; set o_point = 4.0;
    elseif o_effective >= 85 then set o_level = 'A-'; set o_point = 3.7;
    elseif o_effective >= 82 then set o_level = 'B+'; set o_point = 3.3;
    elseif o_effective >= 78 then set o_level = 'B'; set o_point = 3.0;
    elseif o_effective >= 75 then set o_level = 'B-'; set o_point = 2.7;
    elseif o_effective >= 72 then set o_level = 'C+'; set o_point = 2.3;
    elseif o_effective >= 68 then set o_level = 'C'; set o_point = 2.0;
    elseif o_effective >= 66 then set o_level = 'C-'; set o_point = 1.7;
    elseif o_effective >= 64 then set o_level = 'D'; set o_point = 1.5;
    elseif o_effective >= 60 then set o_level = 'D-'; set o_point = 1.0;
    else set o_level = 'F'; set o_point = 0.0;
    end if;
  elseif p_score_type = '等级制' then
    if p_input_level = '优' then set o_point = 4.0;
    elseif p_input_level = '良' then set o_point = 3.0;
    elseif p_input_level = '中' then set o_point = 2.0;
    elseif p_input_level = '及格' then set o_point = 1.5;
    else set o_level = '不及格'; set o_point = 0.0;
    end if;
  elseif p_score_type = '二级制' then
    if p_input_level = 'P' or o_effective >= 60 then set o_level = 'P';
    else set o_level = 'L';
    end if;
    set o_point = null;
  end if;
end//

create trigger trg_edu_selection_after_insert
after insert on edu_selection
for each row
begin
  if new.status = '0' then
    update edu_open_course
       set selected_count = selected_count + 1
     where open_course_id = new.open_course_id
       and selected_count < capacity;
  end if;
end//

create trigger trg_edu_selection_after_update
after update on edu_selection
for each row
begin
  if old.status = '0' and new.status = '1' then
    update edu_open_course
       set selected_count = greatest(selected_count - 1, 0)
     where open_course_id = new.open_course_id;
  elseif old.status = '1' and new.status = '0' then
    update edu_open_course
       set selected_count = selected_count + 1
     where open_course_id = new.open_course_id
       and selected_count < capacity;
  end if;
end//

create trigger trg_edu_grade_before_insert
before insert on edu_grade
for each row
begin
  call proc_calc_grade(new.usual_score, new.final_score, new.makeup_score, new.score_type, new.grade_level,
                       @total_score, @effective_score, @grade_level, @grade_point);
  set new.total_score = @total_score;
  set new.effective_score = @effective_score;
  set new.grade_level = @grade_level;
  set new.grade_point = @grade_point;
end//

create trigger trg_edu_grade_before_update
before update on edu_grade
for each row
begin
  call proc_calc_grade(new.usual_score, new.final_score, new.makeup_score, new.score_type, new.grade_level,
                       @total_score, @effective_score, @grade_level, @grade_point);
  set new.total_score = @total_score;
  set new.effective_score = @effective_score;
  set new.grade_level = @grade_level;
  set new.grade_point = @grade_point;
end//

drop procedure if exists proc_student_transcript//
create procedure proc_student_transcript(in p_student_id bigint, in p_term_id bigint)
begin
  select c.course_name as courseName,
         c.credit as credit,
         g.score_type as scoreType,
         case when g.score_type = '百分制' then cast(g.effective_score as char) else g.grade_level end as resultValue,
         g.grade_point as gradePoint,
         g.grade_mark as gradeMark
    from edu_grade g
    join edu_selection s on s.selection_id = g.selection_id
    join edu_course c on c.course_id = s.course_id
   where s.student_id = p_student_id
     and (p_term_id is null or s.term_id = p_term_id)
     and g.is_submitted = '1';
end//

drop procedure if exists proc_course_grade_distribution//
create procedure proc_course_grade_distribution(in p_open_course_id bigint)
begin
  select '90-100' as scoreBand, count(*) as total from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id and g.effective_score >= 90
  union all
  select '80-89', count(*) from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id and g.effective_score >= 80 and g.effective_score < 90
  union all
  select '70-79', count(*) from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id and g.effective_score >= 70 and g.effective_score < 80
  union all
  select '60-69', count(*) from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id and g.effective_score >= 60 and g.effective_score < 70
  union all
  select '0-59', count(*) from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id and g.effective_score < 60
  union all
  select 'AVG', round(coalesce(avg(g.effective_score),0),2) from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id
  union all
  select 'MAX', coalesce(max(g.effective_score),0) from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id
  union all
  select 'MIN', coalesce(min(g.effective_score),0) from edu_grade g join edu_selection s on s.selection_id = g.selection_id where s.open_course_id = p_open_course_id
  union all
  select 'UNINPUT', count(*) from edu_selection s left join edu_grade g on g.selection_id = s.selection_id where s.open_course_id = p_open_course_id and g.grade_id is null;
end//
delimiter ;

-- 性能优化索引
alter table edu_selection add index idx_student_term (student_id, term_id);
alter table edu_selection add index idx_open_course (open_course_id);
alter table edu_grade add index idx_selection_submit (selection_id, is_submitted);
alter table edu_open_course add index idx_term_status (term_id, status);
alter table edu_open_course add index idx_teacher (teacher_id);
alter table edu_open_course add index idx_course (course_id);

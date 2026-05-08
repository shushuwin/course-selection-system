
# Codex 精炼提示词 · 基于 RuoYi 的教学事务管理系统

> 用途：将本文件整体发送给 Codex，用于在现有 RuoYi 项目中完成数据库实验项目。  
> 核心要求：**必须基于 RuoYi 前后端分离版实现，不允许改成独立 Vue + Express / Node / 其他后端项目。**

---

## 1. 任务定义

基于 **RuoYi-Vue 前后端分离版**，在不修改框架核心代码的前提下，新增 `edu` 教务管理业务模块。

登录、鉴权、用户、角色、菜单、字典、日志、代码生成等基础功能 **全部复用 RuoYi 已有实现**，不得重复开发。

本项目需支持两个运行环境：

- **本地环境**：用于开发阶段的功能调试与验证；
- **云服务器 Linux 环境**：用于最终交付和运行。

请在 `README.md` 中提供完整说明，包括：

- 本地开发启动步骤；
- School 数据库初始化步骤；
- RuoYi 后端启动步骤；
- RuoYi 前端启动步骤；
- 云服务器部署步骤；
- JDK 17、MySQL 8.0、Nginx 安装配置；
- 后端打包、上传、启动命令；
- 前端构建、上传、Nginx 静态部署；
- 测试账号说明。

---

## 2. RuoYi 使用原则

### 2.1 必须复用 RuoYi

必须复用以下 RuoYi 原有能力：

```text
sys_user        用户
sys_role        角色
sys_menu        菜单和按钮权限
sys_role_menu   角色菜单关联
sys_dict_*      字典
sys_oper_log    操作日志
sys_logininfor  登录日志
登录认证
JWT 鉴权
权限注解
菜单路由
统一返回 AjaxResult
统一分页 TableDataInfo
统一异常 ServiceException
```

### 2.2 禁止事项

禁止：

1. 重写登录系统；
2. 重写用户表；
3. 重写角色系统；
4. 重写菜单系统；
5. 另建 `user_accounts` 表替代 `sys_user`；
6. 另建权限表替代 `sys_role`、`sys_menu`、`sys_role_menu`；
7. 绕过 `@PreAuthorize` 做权限控制；
8. 将项目改成普通 Vue + Node/Express + MySQL 系统；
9. 脱离 RuoYi 新建一套独立前后端工程。

### 2.3 允许的必要改动

原则上不修改 RuoYi 框架核心代码。

如果为了完成模块扫描、Mapper 扫描、路由挂载、菜单加载、打包部署而必须修改已有配置文件，允许做最小必要改动，但必须在 `README.md` 的「RuoYi 集成说明」中写清楚：

```text
修改文件
修改原因
修改内容
是否影响框架原有功能
```

---

## 3. 技术栈

### 3.1 后端

使用当前 RuoYi 项目后端技术栈：

```text
Spring Boot
Spring Security
JWT
MyBatis / MyBatis-Plus
MySQL 8.0
Maven
```

实现时以当前项目实际依赖为准。  
如果当前 RuoYi 项目使用 MyBatis，则按 RuoYi 原生 MyBatis + XML 风格实现。  
如果当前项目已集成 MyBatis-Plus，则可以按 MyBatis-Plus 规范实现，但仍需保持 RuoYi 代码风格。

### 3.2 前端

使用当前 RuoYi 前端技术栈：

```text
RuoYi-Vue：Vue 2 + Element UI
RuoYi-Vue3：Vue 3 + Element Plus
```

请先判断当前仓库到底是 `RuoYi-Vue` 还是 `RuoYi-Vue3`，再按实际版本实现。

不得在 RuoYi 项目外另建前端工程。

---

## 4. 开发前检查

开始编码前，先在项目根目录执行以下命令进行环境探测。

> ⚠️ 注意：以下命令适用于 **Linux / macOS** 环境。Windows 用户请在 **Git Bash** 或 **WSL** 中执行。

```bash
pwd
ls -la
find .. -maxdepth 3 \( -iname 'AGENTS.md' -o -iname 'README.md' -o -iname 'pom.xml' -o -iname 'package.json' -o -iname 'vite.config.*' -o -iname 'vue.config.js' -o -iname 'application*.yml' \) 2>/dev/null
```

然后确认：

1. 当前项目是 RuoYi-Vue 还是 RuoYi-Vue3；
2. 后端模块目录位置；
3. 前端目录位置；
4. 当前使用 MyBatis 还是 MyBatis-Plus；
5. 数据库连接配置文件位置；
6. 是否已有 RuoYi 原始 SQL；
7. 是否已有 School 数据库相关 SQL；
8. 当前包名、Mapper XML 路径、Controller 路径。

后续实现必须遵循当前项目实际结构。

---

## 5. 数据库设计

数据库使用 MySQL 8.0，在 School 数据库基础上扩展。新增业务表统一使用 `edu_` 前缀。

### 5.1 新增业务表

```sql
edu_term            -- 学期
edu_course          -- 课程
edu_teacher         -- 教师档案，绑定 sys_user_id
edu_student         -- 学生档案，绑定 sys_user_id
edu_open_course     -- 开课计划
edu_selection       -- 选课记录
edu_grade           -- 成绩
edu_credit_rule     -- 学分规则
edu_schedule_appeal -- 课程时间申诉
edu_teaching_notice -- 教学通知
```

### 5.2 通用字段

所有业务表建议包含 RuoYi 风格通用字段：

```text
create_by
create_time
update_by
update_time
remark
```

需要逻辑删除的表增加：

```text
del_flag char(1) default '0'
```

### 5.3 核心表字段要求

#### edu_term

```text
term_id          bigint 主键
term_name        varchar，学期名称
start_date       date
end_date         date
is_current       char(1)，0/1
selection_open   char(1)，0/1
status           char(1)，0 正常，1 停用
```

#### edu_course

```text
course_id        bigint 主键
course_code      varchar，课程号，唯一
course_name      varchar，课程名
credit           decimal(4,1)
credit_hours     int
course_type      varchar，必修/选修/通识等
score_type       varchar，百分制/等级制/二级制
dept_id          bigint，可关联 sys_dept.dept_id
status           char(1)
```

#### edu_teacher

```text
teacher_id       bigint 主键
teacher_no       varchar，工号，唯一
user_id          bigint，绑定 sys_user.user_id，唯一
teacher_name     varchar
sex              char(1)
title            varchar，职称
dept_id          bigint，关联 sys_dept.dept_id
status           char(1)
```

#### edu_student

```text
student_id       bigint 主键
student_no       varchar，学号，唯一
user_id          bigint，绑定 sys_user.user_id，唯一
student_name     varchar
sex              char(1)
dept_id          bigint，关联 sys_dept.dept_id
major            varchar
grade_year       int
max_credit       decimal(5,1)，每学期最大学分上限，默认 30
status           char(1)
```

#### edu_open_course

```text
open_course_id   bigint 主键
term_id          bigint，关联 edu_term
course_id        bigint，关联 edu_course
teacher_id       bigint，关联 edu_teacher
classroom        varchar
time_slot        varchar，例如 星期三1-4
capacity         int
selected_count   int，默认 0
status           char(1)，0 开放，1 关闭
```

完整性约束：

```sql
UNIQUE KEY uk_term_classroom_time (term_id, classroom, time_slot);
UNIQUE KEY uk_term_teacher_time   (term_id, teacher_id, time_slot);
```

说明：

1. 同一学期、同一教室、同一时间段不能安排两门课；
2. 同一学期、同一教师、同一时间段不能同时上两门课；
3. 同一课程同一学期可以由多位教师分别开设；
4. 同一教师可以在不同时间段多次开设同一课程；
5. **同一教师同一学期是否可以在不同时间段重复开设同一门课程，业务上允许**，数据库层面不做额外约束，由管理员在排课时控制合理性。

#### edu_selection

```text
selection_id     bigint 主键
student_id       bigint，关联 edu_student
open_course_id   bigint，关联 edu_open_course
course_id        bigint，冗余字段，用于唯一约束和查询
term_id          bigint，冗余字段，用于唯一约束和查询
select_time      datetime
status           char(1)，0 已选，1 已退
```

完整性约束：

```sql
UNIQUE KEY uk_student_course_term (student_id, course_id, term_id);
```

说明：

同一学生同一学期不能重复选择同一门课，即使授课教师不同也不允许。

#### edu_grade

```text
grade_id          bigint 主键
selection_id      bigint，关联 edu_selection
usual_score       decimal(5,2)，平时分（0~100）
final_score       decimal(5,2)，期末分（0~100）
total_score       decimal(5,2)，总评分，由触发器自动计算
makeup_score      decimal(5,2)，补考成绩，可为 NULL
effective_score   decimal(5,2)，最终计入成绩，由触发器自动计算
grade_level       varchar，等级描述
grade_point       decimal(3,2)，绩点，由触发器自动计算
score_type        varchar，百分制/等级制/二级制
grade_mark        varchar，空/△/∗/^
is_submitted      char(1)，0 未提交，1 已提交
```

> **grade_level 枚举值说明：**  
> - `score_type = '百分制'` 时，取值范围为：`A / A- / B+ / B / B- / C+ / C / C- / D / D- / F`  
> - `score_type = '等级制'` 时，取值范围为：`优 / 良 / 中 / 及格 / 不及格`  
> - `score_type = '二级制'` 时，取值范围为：`P / L`  
>
> 触发器中必须根据 `score_type` 字段的值，分别进入对应分支处理 `grade_level` 和 `grade_point`，严禁混用不同计分制的等级值。

说明：

1. 百分制课程根据 `effective_score` 计算 GPA；
2. 等级制课程根据 `grade_level` 计算 GPA；
3. 二级制课程 P/L 不计入 GPA；
4. 补考课程使用 `effective_score = GREATEST(total_score, makeup_score)`；
5. 成绩提交后普通教师不可修改；
6. 管理员可以撤回成绩提交，允许重录。

#### edu_credit_rule

```text
rule_id           bigint 主键
dept_id           bigint
major             varchar
course_type       varchar
required_credit   decimal(6,1)
```

#### edu_schedule_appeal

```text
appeal_id          bigint 主键
open_course_id     bigint
teacher_id         bigint
requested_time     varchar
reason             text
audit_status       varchar，PENDING/APPROVED/REJECTED
admin_comment      text
processed_by       varchar
processed_time     datetime
```

#### edu_teaching_notice

```text
notice_id          bigint 主键
open_course_id     bigint，允许为 NULL，NULL 时视为全局广播
teacher_id         bigint
title              varchar
content            text
status             char(1)，0 正常，1 已撤回
```

> **注意**：`open_course_id` 字段**不得添加 NOT NULL 约束**，当其为 NULL 时表示管理员发布的全局通知，面向所有角色可见。

---

## 6. School 基础数据与测试账号

### 6.1 School 基础数据

需要把课程实验中的 School 基础数据导入或迁移到 edu 模块中。

院系：

```text
01 计算机学院 上大东校区三号楼 65347567
02 通讯学院 上大东校区二号楼 65341234
03 材料学院 上大东校区四号楼 65347890
```

学生：

```text
1101 李明 男 1993-03-06 上海 13613005486 02
1102 刘晓明 男 1992-12-08 安徽 18913457890 01
1103 张颖 女 1993-01-05 江苏 18826490423 01
1104 刘晶晶 女 1994-11-06 上海 13331934111 01
1105 刘成刚 男 1991-06-07 上海 18015872567 01
1106 李二丽 女 1993-05-04 江苏 18107620945 01
1107 张晓峰 男 1992-08-16 浙江 13912341078 01
```

教师：

```text
0101 陈迪茂 男 1973-03-06 副教授 3567.00 01
0102 马小红 女 1972-12-08 讲师 2845.00 01
0201 张心颖 女 1960-01-05 教授 4200.00 02
0103 吴宝钢 男 1980-11-06 讲师 2554.00 01
```

课程：

```text
08305001 离散数学 4 40 01
08305002 数据库原理 4 50 01
08305003 数据结构 4 50 01
08305004 系统结构 6 60 01
08301001 分子物理学 4 40 03
08302001 通信学 3 30 02
```

学期：

```text
2012-2013秋季
2012-2013冬季
2013-2014秋季
2013-2014冬季
2025-2026春季
```

其中 `2025-2026春季` 作为当前演示学期：

```text
is_current = 1
selection_open = 1
```

演示学期开课：

```text
2025-2026春季 数据库原理 0101 星期四1-4 capacity 3 status 开放
2025-2026春季 数据结构 0102 星期二5-8 capacity 60 status 开放
2025-2026春季 离散数学 0103 星期三5-8 capacity 60 status 开放
2025-2026春季 通信学 0201 星期一5-8 capacity 60 status 开放
```

### 6.2 RuoYi 账号绑定

学生、教师都必须创建或绑定到 `sys_user`。

默认账号：

```text
管理员：admin / 当前 RuoYi 默认管理员密码
教师：0101 / 123456
教师：0102 / 123456
教师：0103 / 123456
教师：0201 / 123456
学生：1101 / 123456
学生：1102 / 123456
学生：1103 / 123456
学生：1104 / 123456
学生：1105 / 123456
学生：1106 / 123456
学生：1107 / 123456
```

要求：

1. 教师账号分配教师角色；
2. 学生账号分配学生角色；
3. `edu_teacher.user_id` 绑定教师 `sys_user.user_id`；
4. `edu_student.user_id` 绑定学生 `sys_user.user_id`；
5. 密码必须使用 RuoYi 当前密码加密方式（默认为 **BCrypt**），**不允许明文入库**；
6. `seed_data.sql` 中插入的密码字段应直接使用已加密的 BCrypt 哈希值，`123456` 对应的 BCrypt 示例哈希如下（可直接复制使用）：

```text
$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2
```

> 如当前 RuoYi 项目改用了其他加密方式（如 MD5），请以项目实际 `PasswordEncoder` 实现为准，并在 README 中说明。

---

## 7. 触发器要求

至少实现 2 个触发器，并被系统实际触发。

### 7.1 选课人数维护触发器

功能：

```text
选课成功后，edu_open_course.selected_count + 1
退课后（status 从 '0' 改为 '1'），edu_open_course.selected_count - 1
```

如果退课采用逻辑退课，即 `edu_selection.status` 从 `0` 改为 `1`，需要在 UPDATE 触发器中处理。

建议触发器：

```sql
trg_edu_selection_after_insert
trg_edu_selection_after_update
```

要求：

1. 防止已选人数小于 0；
2. 防止容量统计错误；
3. README 中说明该触发器如何被选课/退课功能实际触发。

### 7.2 成绩计算触发器

功能：

```text
成绩录入或修改后，自动计算总评分、有效成绩、成绩等级、绩点
```

建议触发器：

```sql
trg_edu_grade_before_insert
trg_edu_grade_before_update
```

计算规则：

> ✅ **已修正**：总评分权重之和必须等于 1.0，使用以下公式：

```text
total_score = usual_score × 0.3 + final_score × 0.7
effective_score = GREATEST(total_score, COALESCE(makeup_score, total_score))
```

> 权重可根据实际教学要求调整（如平时 0.4 + 期末 0.6），但无论使用哪种比例，两者之和必须等于 1.0，并在代码注释和 README 中说明所选比例。

百分制 GPA（基于 `effective_score` 计算）：

```text
90 ~ 100   → grade_point 4.0，grade_level A
85 ~ 89.9  → grade_point 3.7，grade_level A-
82 ~ 84.9  → grade_point 3.3，grade_level B+
78 ~ 81.9  → grade_point 3.0，grade_level B
75 ~ 77.9  → grade_point 2.7，grade_level B-
72 ~ 74.9  → grade_point 2.3，grade_level C+
68 ~ 71.9  → grade_point 2.0，grade_level C
66 ~ 67.9  → grade_point 1.7，grade_level C-
64 ~ 65.9  → grade_point 1.5，grade_level D
60 ~ 63.9  → grade_point 1.0，grade_level D-
 0 ~ 59.9  → grade_point 0.0，grade_level F
```

等级制 GPA（基于 `grade_level` 计算，`usual_score` / `final_score` 可为空）：

```text
优     → grade_point 4.0
良     → grade_point 3.0
中     → grade_point 2.0
及格   → grade_point 1.5
不及格 → grade_point 0.0
```

二级制（不计入 GPA）：

```text
P 或 effective_score >= 60 → grade_level P，grade_point NULL，不计入 GPA
L 或 effective_score  < 60 → grade_level L，grade_point NULL，不计入 GPA
```

---

## 8. 存储过程要求

至少实现 1 个存储过程，建议实现 2 个，并由后端接口调用、前端页面展示结果。

> **调用方式说明**：后端通过 MyBatis 调用存储过程，XML 示例：
>
> ```xml
> <select id="callStudentTranscript" statementType="CALLABLE" resultType="map">
>   {CALL proc_student_transcript(#{pStudentId}, #{pTermId})}
> </select>
> ```
>
> 如存储过程返回多个结果集，需在 JDBC URL 中开启 `allowMultiQueries=true&generateSimpleParameterMetadata=true`，并在 README 中说明。

### 8.1 学生成绩单与 GPA 统计

```sql
proc_student_transcript(IN p_student_id BIGINT, IN p_term_id BIGINT)
```

返回明细：

```text
课程名
学分
计分制
总评分 / 等级
绩点
标记（△ / ∗ / ^）
```

返回汇总：

```text
本学期已修学分（排除 F / L / 不及格）
本学期 GPA = Σ(绩点 × 学分) / Σ学分，严格排除 P/L 二级制课程
累计跨学期 GPA
```

### 8.2 课程成绩分布

```sql
proc_course_grade_distribution(IN p_open_course_id BIGINT)
```

返回：

```text
各分数段人数与占比
平均分
最高分
最低分
及格率
优秀率（>= 90 分）
未录入人数
```

---

## 9. 后端实现要求

### 9.1 四层结构

每张业务表对应标准四层：

```text
Controller
Service / ServiceImpl
Mapper
Mapper XML
Domain
```

示例：

```text
EduStudent.java
EduStudentMapper.java
EduStudentMapper.xml
IEduStudentService.java
EduStudentServiceImpl.java
EduStudentController.java
```

### 9.2 建议目录

根据当前 RuoYi 项目结构新增：

```text
ruoyi-system/src/main/java/com/ruoyi/system/domain/edu/
ruoyi-system/src/main/java/com/ruoyi/system/mapper/edu/
ruoyi-system/src/main/java/com/ruoyi/system/service/edu/
ruoyi-system/src/main/java/com/ruoyi/system/service/edu/impl/
ruoyi-system/src/main/resources/mapper/edu/
ruoyi-admin/src/main/java/com/ruoyi/web/controller/edu/
```

如果当前项目包名不同，以实际包名为准。

### 9.3 返回格式

统一使用 RuoYi 风格：

```java
AjaxResult.success()
AjaxResult.error()
TableDataInfo
```

分页接口使用：

```java
startPage();
getDataTable(list);
```

### 9.4 权限注解

所有接口必须使用 `@PreAuthorize`。

权限字符：

```text
edu:student:list / add / edit / remove
edu:teacher:list / add / edit / remove
edu:course:list / add / edit / remove
edu:term:list / add / edit / remove
edu:openCourse:list / add / edit / remove
edu:selection:select / drop / list
edu:grade:list / input / submit / revoke
edu:appeal:apply / list / audit
edu:credit:query
edu:statistics:view
edu:notice:list / add / edit / remove
```

### 9.5 操作日志

关键操作使用 RuoYi 日志注解：

```java
@Log(title = "学生选课", businessType = BusinessType.INSERT)
@Log(title = "学生退课", businessType = BusinessType.UPDATE)
@Log(title = "成绩录入", businessType = BusinessType.UPDATE)
@Log(title = "成绩提交", businessType = BusinessType.UPDATE)
@Log(title = "开课管理", businessType = BusinessType.INSERT)
@Log(title = "调课申诉", businessType = BusinessType.INSERT)
```

### 9.6 业务异常

所有业务异常通过 `ServiceException` 统一抛出，禁止直接返回裸字符串错误。

---

## 10. 核心业务逻辑

### 10.1 选课

学生选课必须满足：

1. 当前学期选课窗口开放；
2. 开课计划状态为开放；
3. 容量未满；
4. 同一学期同一课程未重复选；
5. **学生已选课程时间段不冲突**（由后端 Service 层实现，查询该学生当前学期所有已选且未退课的 `time_slot`，与目标 `time_slot` 做字符串或解析比较，冲突则抛出 `ServiceException`）；
6. 本学期已选学分 + 本课程学分 ≤ 学生最大学分上限；
7. 学生只能给自己选课，不能通过前端传入 studentId 给别人选课。

后端必须通过当前登录用户绑定的 `edu_student.student_id` 获取学生身份。

### 10.2 退课

规则：

1. 只能退自己的课；
2. 选课窗口期内可退；
3. 已有已提交成绩的课程不允许退课；
4. 推荐逻辑退课：`edu_selection.status = '1'`；
5. 触发器自动释放容量。

### 10.3 成绩录入

规则：

1. 教师只能操作自己名下课程；
2. 教师不能修改其他教师课程成绩；
3. 成绩字段必须在 0 ~ 100；
4. 触发器自动计算总评分、有效成绩、等级、绩点；
5. 支持成绩标记：
   - `△` 补考
   - `∗` 缓考
   - `^` 认定

### 10.4 成绩提交

规则：

1. `is_submitted = 1` 后普通教师不可修改；
2. 管理员可以撤回重录；
3. 学生只能查看已提交成绩，或根据实际需求查看全部已录入成绩，但必须在 README 中说明。

### 10.5 成绩查询

规则：

1. 学生强制 `WHERE student_id = 当前登录学生ID`；
2. 教师只能查询本人课程下的学生成绩；
3. 管理员可以查询全部；
4. 前端过滤只做辅助，权限必须在后端实现。

### 10.6 课程时间申诉

教师端：

```text
查看本人开课计划
点击"申请调课"
填写期望调换时间和申诉原因
提交后状态为 PENDING
```

管理员端：

```text
查看待审核申诉
批准：校验新时间段教师和教室不冲突，然后修改 edu_open_course.time_slot
驳回：填写批注
处理后通过 edu_teaching_notice 通知教师（或 RuoYi 站内通知机制，以实际集成方式为准）
```

### 10.7 教学通知

**发布规则：**

1. 教师只能发布自己名下开课计划对应的通知，后端通过当前登录用户绑定的 `edu_teacher.teacher_id` 校验，不允许跨课程发布；
2. 管理员可以发布全局通知，`open_course_id` 为 `NULL` 时视为全局广播，面向所有角色可见；
3. 通知发布后不支持学生回复，仅单向推送；
4. 通知状态：`0` 正常，`1` 已撤回；教师和管理员可撤回自己发布的通知，撤回后学生端不再展示。

**查看规则：**

1. 学生只能查看自己已选课程对应开课计划的通知，以及全局通知（`open_course_id IS NULL`）；
2. 教师只能查看和管理自己发布的通知；
3. 管理员可以查看全部通知；
4. 以上过滤逻辑**必须在后端实现**，前端过滤仅辅助展示。

**前端交互：**

1. 教师端：在「我的课表」或独立「教学通知」页面，选择开课计划后填写标题和正文发布；
2. 学生端：在「教学通知」页面按时间倒序展示所有可见通知，标注来源课程名和发布教师；
3. 管理员端：可查看全部通知列表，支持撤回任意通知。

---

## 11. 前端实现要求

### 11.1 页面目录

在 RuoYi 前端中新增：

```text
src/views/edu/
  student/
  teacher/
  course/
  term/
  openCourse/
  appeal/
  selection/
  grade/
  credit/
  statistics/
  notice/
```

新增接口文件：

```text
src/api/edu/student.js
src/api/edu/teacher.js
src/api/edu/course.js
src/api/edu/term.js
src/api/edu/openCourse.js
src/api/edu/selection.js
src/api/edu/grade.js
src/api/edu/appeal.js
src/api/edu/credit.js
src/api/edu/statistics.js
src/api/edu/notice.js
```

### 11.2 页面清单与角色可见性

| 页面 | 管理员 | 教师 | 学生 |
|---|:---:|:---:|:---:|
| 学生管理 | ✅ | ❌ | ❌ |
| 教师管理 | ✅ | ❌ | ❌ |
| 课程管理 | ✅ | ❌ | ❌ |
| 学期管理 | ✅ | ❌ | ❌ |
| 开课计划管理 | ✅ | ❌ | ❌ |
| 课程时间申诉审核 | ✅ | ❌ | ❌ |
| 课程时间申诉申请 | ❌ | ✅ | ❌ |
| 选课中心 | ❌ | ❌ | ✅ |
| 我的课表 | ❌ | ✅ | ✅ |
| 成绩录入 | ❌ | ✅ | ❌ |
| 我的成绩 | ❌ | ❌ | ✅ |
| 学分完成情况 | ✅ | ❌ | ✅ |
| 教学通知 | ✅ | ✅ | ✅ |
| 统计分析 | ✅ | ✅ | ✅ |

> **注1**：管理员查看学分完成情况时，可查询所有学生的学分完成情况。  
> **注2**：「统计分析」页面使用同一路由入口，根据当前登录角色在组件内分支渲染不同内容（管理员/教师/学生各自的统计视图），不得拆分为三个独立路由。详见第 12 节。

### 11.3 前端权限

1. 所有按钮通过 RuoYi 权限指令控制；
2. Vue2 项目使用 `v-hasPermi`；
3. Vue3 项目按当前 RuoYi-Vue3 权限指令使用；
4. 页面数据必须由后端按角色过滤；
5. 前端过滤仅用于展示优化。

### 11.4 页面风格

保持 RuoYi 后台系统风格，要求：

1. 表格有搜索栏；
2. 表格有分页；
3. 表单使用弹窗或抽屉；
4. 状态使用标签展示；
5. 统计页面使用卡片、表格、简单图表；
6. 成功、失败、加载中都有明确反馈；
7. 页面中文展示；
8. 不出现纯 HTML 原生按钮和无样式表格。

---

## 12. 统计分析

统计分析使用**同一路由入口**，根据当前登录角色在组件内部分支渲染，不得拆成三个独立页面路由。

实现建议：在 `statistics/index.vue` 中通过 `store.getters.roles` 判断角色，动态渲染对应子组件：

```text
statistics/
  index.vue          ← 路由入口，角色判断
  components/
    AdminStats.vue   ← 管理员视图
    TeacherStats.vue ← 教师视图
    StudentStats.vue ← 学生视图
```

### 12.1 管理员

展示：

1. 在校学生数；
2. 本学期开课门数；
3. 已提交成绩课程数；
4. 平均选课学分；
5. 各课程选课人数排行；
6. 全校成绩分布；
7. 不及格率 Top 5 课程；
8. 学分完成率分布；
9. 各学期全校平均 GPA 走势。

### 12.2 教师

展示：

1. 下拉切换学期和课程；
2. 平均分；
3. 最高分；
4. 最低分；
5. 及格率；
6. 优秀率；
7. 成绩分布直方图；
8. 班级排名表（学号脱敏，仅显示后 4 位）。

### 12.3 学生

展示：

1. 分学期 GPA 折线图；
2. 累计 GPA；
3. 已修学分；
4. 毕业要求学分；
5. 完成率；
6. 各学期成绩明细。

---

## 13. 菜单与权限初始化 SQL

必须提供：

```text
sql/menu_init.sql
```

功能：

1. 向 `sys_menu` 插入 edu 模块完整菜单树；
2. 插入页面菜单；
3. 插入按钮权限；
4. 关联管理员、教师、学生角色；
5. 保证不同角色登录后看到不同菜单。

建议菜单树：

```text
教学事务管理
├── 基础信息
│   ├── 学生管理
│   ├── 教师管理
│   ├── 课程管理
│   └── 学期管理
├── 开课管理
│   ├── 开课计划
│   └── 课程时间申诉
├── 学生选课
│   ├── 选课中心
│   └── 我的课表
├── 成绩管理
│   ├── 成绩录入
│   └── 我的成绩
├── 学分管理
│   └── 学分完成情况
├── 教学通知
└── 统计分析
```

---

## 14. 交付清单

最终至少交付以下内容：

```text
sql/
  edu_tables.sql          # 建表 + 索引 + 触发器 + 存储过程
  menu_init.sql           # 菜单权限 + 角色关联初始化
  seed_data.sql           # School 基础数据 + 演示数据 + 测试账号绑定数据（密码使用 BCrypt 哈希）

ruoyi-system/src/.../
  domain/edu/Edu*.java
  mapper/edu/Edu*Mapper.java
  resources/mapper/edu/Edu*Mapper.xml
  service/edu/IEdu*Service.java
  service/edu/impl/Edu*ServiceImpl.java

ruoyi-admin/src/.../
  controller/edu/Edu*Controller.java

ruoyi-ui/src/api/edu/
  *.js

ruoyi-ui/src/views/edu/
  student/
  teacher/
  course/
  term/
  openCourse/
  appeal/
  selection/
  grade/
  credit/
  statistics/
  notice/

README.md
账号说明.txt
docs/
  实验报告.md
  数据库设计说明.md
  系统功能说明.md
  本地运行说明.md
  部署说明.md
```

如果当前项目目录名不同，以实际 RuoYi 项目结构为准。

---

## 15. README 要求

`README.md` 必须包含：

1. 项目简介；
2. 基于 RuoYi 的说明；
3. 技术栈；
4. 目录结构；
5. 数据库初始化步骤；
6. 后端启动步骤；
7. 前端启动步骤；
8. 默认账号；
9. 主要功能；
10. 触发器说明（说明被哪个业务操作实际触发）；
11. 存储过程说明（说明调用方式和前端展示位置）；
12. 本地开发说明；
13. 云服务器部署说明；
14. RuoYi 集成说明（列出所有修改的框架文件及原因）；
15. 常见问题。

---

## 16. 云服务器部署说明

`README.md` 或 `docs/部署说明.md` 中必须包含：

1. JDK 17 安装与配置；
2. MySQL 8.0 安装；
3. **Redis 安装与配置**（RuoYi 前后端分离版默认依赖 Redis 用于 Token 缓存和验证码，**必须安装**，请在 `application-prod.yml` 中配置正确的 Redis 连接信息）；
4. Nginx 安装；
5. 初始化 School 数据库；
6. 导入 RuoYi 原始 SQL；
7. 导入 edu 模块 SQL；
8. 后端打包：

```bash
mvn clean package -DskipTests
```

9. 后端上传与启动：

```bash
nohup java -jar ruoyi-admin.jar --spring.profiles.active=prod > ruoyi.log 2>&1 &
```

10. 前端构建：

```bash
npm run build:prod
```

11. Nginx 静态部署；
12. Nginx 反向代理配置；
13. 防火墙端口放行说明；
14. 数据库密码、服务器 IP、域名等敏感配置必须使用占位符，不得硬编码真实信息。

---

## 17. 约束

1. 不修改 RuoYi 框架核心代码；
2. 必要配置改动必须在 README 中说明；
3. 所有配置中的 IP、域名、数据库密码、JWT 密钥等敏感信息使用占位符；
4. 数据库字段使用下划线命名；
5. Java 字段使用驼峰命名；
6. 所有业务异常通过 `ServiceException` 抛出；
7. 所有接口权限通过 `@PreAuthorize` 控制；
8. 所有按钮权限通过 RuoYi 权限指令控制；
9. 二级制课程 P/L 在所有 GPA 计算中严格排除；
10. 补考成绩取两次成绩中较高者参与 GPA 计算；
11. 学生、教师数据必须绑定 RuoYi 的 `sys_user`；
12. 不允许新增独立登录体系；
13. 不允许脱离 RuoYi 另建项目；
14. 触发器中必须根据 `score_type` 字段分支处理 `grade_level` 和 `grade_point`，严禁混用不同计分制的等级枚举值；
15. 成绩总评公式权重之和必须等于 1.0，所选比例须在代码注释和 README 中说明。

---

## 18. 最终执行指令

从现在开始，请直接在当前 RuoYi 项目中新增 `edu` 教务管理模块。

请先识别当前 RuoYi 版本和目录结构，再开始实现。  
实现时以本文件为主体需求。  
不得改成独立 Vue + Express / Node 项目。  
不得重写 RuoYi 的登录、鉴权、用户、角色、菜单、日志系统。

优先保证：

1. 项目可编译；
2. 后端可启动；
3. 前端可启动；
4. 管理员、教师、学生可登录；
5. 不同角色菜单不同；
6. 学生可选课；
7. 教师可录入成绩；
8. 学生可查成绩和学分；
9. 触发器被实际触发；
10. 存储过程被实际调用。

完成后请输出：

1. 新增 / 修改文件清单；
2. 数据库初始化步骤；
3. 后端启动命令；
4. 前端启动命令；
5. 默认账号；
6. 主要功能说明；
7. RuoYi 集成说明；
8. 仍需人工确认或配置的事项。

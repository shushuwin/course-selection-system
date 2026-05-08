# 基于 RuoYi-Vue 的教学事务管理系统

本项目基于 RuoYi-Vue 3.9.2 前后端分离版扩展 `edu` 教务业务模块，复用 RuoYi 原有登录、JWT 鉴权、用户、角色、菜单、日志、权限注解、统一返回和分页能力。

## 技术栈

- 后端：JDK 17、Spring Boot 4、Spring Security、JWT、MyBatis XML、MySQL 8.0、Redis、Maven
- 前端：Vue 2、Element UI、Vue CLI、Axios
- 数据库：RuoYi 原始库表 + `edu_` 教务业务表

## 目录结构

```text
sql/edu_tables.sql      建表、索引、触发器、存储过程
sql/menu_init.sql       教务菜单、按钮权限、教师/学生角色
sql/seed_data.sql       School 基础数据、演示开课、测试账号
ruoyi-system/src/main/java/com/ruoyi/system/domain/edu
ruoyi-system/src/main/java/com/ruoyi/system/mapper/edu
ruoyi-system/src/main/java/com/ruoyi/system/service/edu
ruoyi-system/src/main/resources/mapper/edu
ruoyi-admin/src/main/java/com/ruoyi/web/controller/edu
ruoyi-ui/src/api/edu
ruoyi-ui/src/views/edu
docs/
```

## 数据库初始化

1. 新建 MySQL 8.0 数据库，例如 `ry-vue`，字符集使用 `utf8mb4`。
2. 导入 RuoYi 原始脚本：`sql/ry_20260417.sql`。
3. 导入定时任务脚本：`sql/quartz.sql`。
4. 导入教务建表脚本：`sql/edu_tables.sql`。
5. 导入菜单权限脚本：`sql/menu_init.sql`。
6. 导入 School 演示数据：`sql/seed_data.sql`。
7. 修改 `ruoyi-admin/src/main/resources/application-druid.yml` 中的数据库地址、用户名、密码。
8. 确保 Redis 已启动，配置见 `ruoyi-admin/src/main/resources/application.yml`。

## 本地启动

后端：

```bash
mvn clean package -DskipTests
cd ruoyi-admin
mvn spring-boot:run
```

前端：

```bash
cd ruoyi-ui
npm install
npm run dev
```

访问前端默认地址：`http://localhost:80`，后端默认端口：`8080`。

## 默认账号

- 管理员：`admin / 123456`
- 教师：`0101 / 123456`、`0102 / 123456`、`0103 / 123456`、`0201 / 123456`
- 学生：`1101 / 123456` 至 `1107 / 123456`

`seed_data.sql` 中测试用户密码使用 RuoYi BCrypt 哈希，不存明文。

## 主要功能

- 基础信息：学生、教师、课程、学期
- 开课管理：开课计划、课程时间申诉与审核
- 学生选课：选课中心、我的课表、退课
- 成绩管理：教师录入成绩、提交成绩，管理员撤回
- 学分管理：学生成绩单与学分完成情况
- 教学通知：教师课程通知、管理员全局通知、撤回
- 统计分析：同一路由按管理员/教师/学生角色渲染不同视图

## 触发器说明

- `trg_edu_selection_after_insert`：学生调用 `/edu/selection/select/{openCourseId}` 选课成功后触发，维护 `edu_open_course.selected_count + 1`。
- `trg_edu_selection_after_update`：学生调用 `/edu/selection/drop/{selectionId}` 退课，将 `edu_selection.status` 从 `0` 改为 `1` 后触发，维护 `selected_count - 1`。
- `trg_edu_grade_before_insert`、`trg_edu_grade_before_update`：教师调用 `/edu/grade/input` 录入或修改成绩时触发，按平时分 0.3 + 期末分 0.7 计算总评、有效成绩、等级和绩点。

## 存储过程说明

- `proc_student_transcript(student_id, term_id)`：由 `/edu/grade/transcript` 调用，在 `学分完成情况` 页面展示。
- `proc_course_grade_distribution(open_course_id)`：由 `/edu/statistics/distribution` 调用，在教师统计视图中展示。
- 若存储过程扩展为多结果集，JDBC URL 需加入 `allowMultiQueries=true&generateSimpleParameterMetadata=true`。

## RuoYi 集成说明

本次没有修改 RuoYi 登录、鉴权、用户、角色、菜单、日志等核心实现。新增内容均挂载在 RuoYi 既有扫描范围：

```text
新增 ruoyi-system/src/main/java/com/ruoyi/system/domain/edu
新增 ruoyi-system/src/main/java/com/ruoyi/system/mapper/edu
新增 ruoyi-system/src/main/resources/mapper/edu
新增 ruoyi-admin/src/main/java/com/ruoyi/web/controller/edu
新增 ruoyi-ui/src/api/edu 和 src/views/edu
```

RuoYi 现有 `typeAliasesPackage: com.ruoyi.**.domain` 与 `mapperLocations: classpath*:mapper/**/*Mapper.xml` 已覆盖新增模块，无需改扫描配置。

## 云服务器部署

1. 安装 JDK 17，并配置 `JAVA_HOME`。
2. 安装 MySQL 8.0，创建数据库并按上文导入脚本。
3. 安装 Redis，确认 `host/port/password/database` 与 `application-prod.yml` 匹配。
4. 安装 Nginx。
5. 后端打包：

```bash
mvn clean package -DskipTests
```

6. 上传 `ruoyi-admin/target/ruoyi-admin.jar` 到服务器并启动：

```bash
nohup java -jar ruoyi-admin.jar --spring.profiles.active=prod > ruoyi.log 2>&1 &
```

7. 前端构建：

```bash
cd ruoyi-ui
npm install
npm run build:prod
```

8. 上传 `ruoyi-ui/dist` 到 Nginx 静态目录，配置 `/prod-api/` 反向代理到后端 `http://<server-ip>:8080/`。
9. 放行 80、443、8080、3306、6379 等必要端口。数据库密码、服务器 IP、域名、JWT 密钥均使用部署环境真实配置，不写入仓库。

## 常见问题

- 后端登录失败：检查 Redis 是否启动。
- 前端接口 404：检查 Nginx 或 Vue 代理中的 `/prod-api` 是否转发到后端。
- 菜单不可见：确认已导入 `menu_init.sql`，并且用户绑定了教师或学生角色。
- 选课人数不变化：确认 `edu_tables.sql` 中触发器已成功创建。

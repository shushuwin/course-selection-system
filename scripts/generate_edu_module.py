from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

JAVA_BASE = ROOT / "ruoyi-system/src/main/java/com/ruoyi/system"
ADMIN_BASE = ROOT / "ruoyi-admin/src/main/java/com/ruoyi/web/controller/edu"
XML_BASE = ROOT / "ruoyi-system/src/main/resources/mapper/edu"
UI_API = ROOT / "ruoyi-ui/src/api/edu"
UI_VIEW = ROOT / "ruoyi-ui/src/views/edu"
DOCS = ROOT / "docs"
SQL = ROOT / "sql"

for p in [
    JAVA_BASE / "domain/edu",
    JAVA_BASE / "mapper/edu",
    JAVA_BASE / "service/edu",
    JAVA_BASE / "service/edu/impl",
    ADMIN_BASE,
    XML_BASE,
    UI_API,
    UI_VIEW,
    DOCS,
    SQL,
]:
    p.mkdir(parents=True, exist_ok=True)

entities = [
    {
        "name": "EduTerm", "path": "term", "title": "学期", "perm": "edu:term",
        "pk": ("termId", "term_id", "Long"),
        "fields": [
            ("termName", "term_name", "String", "学期名称"),
            ("startDate", "start_date", "Date", "开始日期"),
            ("endDate", "end_date", "Date", "结束日期"),
            ("isCurrent", "is_current", "String", "当前学期"),
            ("selectionOpen", "selection_open", "String", "选课开放"),
            ("status", "status", "String", "状态"),
        ],
        "search": ["termName", "isCurrent", "selectionOpen", "status"],
        "required": ["termName"],
    },
    {
        "name": "EduCourse", "path": "course", "title": "课程", "perm": "edu:course",
        "pk": ("courseId", "course_id", "Long"),
        "fields": [
            ("courseCode", "course_code", "String", "课程号"),
            ("courseName", "course_name", "String", "课程名称"),
            ("credit", "credit", "BigDecimal", "学分"),
            ("creditHours", "credit_hours", "Integer", "学时"),
            ("courseType", "course_type", "String", "课程类型"),
            ("scoreType", "score_type", "String", "计分制"),
            ("deptId", "dept_id", "Long", "院系"),
            ("status", "status", "String", "状态"),
        ],
        "search": ["courseCode", "courseName", "courseType", "scoreType", "status"],
        "required": ["courseCode", "courseName"],
    },
    {
        "name": "EduTeacher", "path": "teacher", "title": "教师", "perm": "edu:teacher",
        "pk": ("teacherId", "teacher_id", "Long"),
        "fields": [
            ("teacherNo", "teacher_no", "String", "工号"),
            ("userId", "user_id", "Long", "用户ID"),
            ("teacherName", "teacher_name", "String", "教师姓名"),
            ("sex", "sex", "String", "性别"),
            ("title", "title", "String", "职称"),
            ("deptId", "dept_id", "Long", "院系"),
            ("status", "status", "String", "状态"),
        ],
        "search": ["teacherNo", "teacherName", "title", "status"],
        "required": ["teacherNo", "teacherName"],
    },
    {
        "name": "EduStudent", "path": "student", "title": "学生", "perm": "edu:student",
        "pk": ("studentId", "student_id", "Long"),
        "fields": [
            ("studentNo", "student_no", "String", "学号"),
            ("userId", "user_id", "Long", "用户ID"),
            ("studentName", "student_name", "String", "学生姓名"),
            ("sex", "sex", "String", "性别"),
            ("deptId", "dept_id", "Long", "院系"),
            ("major", "major", "String", "专业"),
            ("gradeYear", "grade_year", "Integer", "年级"),
            ("maxCredit", "max_credit", "BigDecimal", "最大学分"),
            ("status", "status", "String", "状态"),
        ],
        "search": ["studentNo", "studentName", "major", "gradeYear", "status"],
        "required": ["studentNo", "studentName"],
    },
    {
        "name": "EduOpenCourse", "path": "openCourse", "title": "开课计划", "perm": "edu:openCourse",
        "pk": ("openCourseId", "open_course_id", "Long"),
        "fields": [
            ("termId", "term_id", "Long", "学期ID"),
            ("courseId", "course_id", "Long", "课程ID"),
            ("teacherId", "teacher_id", "Long", "教师ID"),
            ("classroom", "classroom", "String", "教室"),
            ("timeSlot", "time_slot", "String", "上课时间"),
            ("capacity", "capacity", "Integer", "容量"),
            ("selectedCount", "selected_count", "Integer", "已选人数"),
            ("status", "status", "String", "状态"),
            ("termName", "term_name", "String", "学期"),
            ("courseName", "course_name", "String", "课程"),
            ("courseCode", "course_code", "String", "课程号"),
            ("teacherName", "teacher_name", "String", "教师"),
            ("credit", "credit", "BigDecimal", "学分"),
            ("scoreType", "score_type", "String", "计分制"),
        ],
        "db_fields": ["termId", "courseId", "teacherId", "classroom", "timeSlot", "capacity", "selectedCount", "status"],
        "search": ["termId", "courseId", "teacherId", "status"],
        "required": ["termId", "courseId", "teacherId", "classroom", "timeSlot"],
    },
    {
        "name": "EduSelection", "path": "selection", "title": "选课记录", "perm": "edu:selection",
        "pk": ("selectionId", "selection_id", "Long"),
        "fields": [
            ("studentId", "student_id", "Long", "学生ID"),
            ("openCourseId", "open_course_id", "Long", "开课ID"),
            ("courseId", "course_id", "Long", "课程ID"),
            ("termId", "term_id", "Long", "学期ID"),
            ("selectTime", "select_time", "Date", "选课时间"),
            ("status", "status", "String", "状态"),
            ("studentNo", "student_no", "String", "学号"),
            ("studentName", "student_name", "String", "学生"),
            ("termName", "term_name", "String", "学期"),
            ("courseName", "course_name", "String", "课程"),
            ("teacherName", "teacher_name", "String", "教师"),
            ("classroom", "classroom", "String", "教室"),
            ("timeSlot", "time_slot", "String", "上课时间"),
            ("credit", "credit", "BigDecimal", "学分"),
            ("isSubmitted", "is_submitted", "String", "成绩提交"),
        ],
        "db_fields": ["studentId", "openCourseId", "courseId", "termId", "selectTime", "status"],
        "search": ["studentId", "termId", "courseId", "openCourseId", "status"],
        "required": [],
    },
    {
        "name": "EduGrade", "path": "grade", "title": "成绩", "perm": "edu:grade",
        "pk": ("gradeId", "grade_id", "Long"),
        "fields": [
            ("selectionId", "selection_id", "Long", "选课ID"),
            ("usualScore", "usual_score", "BigDecimal", "平时分"),
            ("finalScore", "final_score", "BigDecimal", "期末分"),
            ("totalScore", "total_score", "BigDecimal", "总评"),
            ("makeupScore", "makeup_score", "BigDecimal", "补考成绩"),
            ("effectiveScore", "effective_score", "BigDecimal", "有效成绩"),
            ("gradeLevel", "grade_level", "String", "等级"),
            ("gradePoint", "grade_point", "BigDecimal", "绩点"),
            ("scoreType", "score_type", "String", "计分制"),
            ("gradeMark", "grade_mark", "String", "成绩标记"),
            ("isSubmitted", "is_submitted", "String", "提交状态"),
            ("studentNo", "student_no", "String", "学号"),
            ("studentName", "student_name", "String", "学生"),
            ("courseName", "course_name", "String", "课程"),
            ("teacherName", "teacher_name", "String", "教师"),
            ("openCourseId", "open_course_id", "Long", "开课ID"),
            ("termId", "term_id", "Long", "学期ID"),
        ],
        "db_fields": ["selectionId", "usualScore", "finalScore", "totalScore", "makeupScore", "effectiveScore", "gradeLevel", "gradePoint", "scoreType", "gradeMark", "isSubmitted"],
        "search": ["selectionId", "scoreType", "isSubmitted", "termId", "openCourseId"],
        "required": ["selectionId"],
    },
    {
        "name": "EduCreditRule", "path": "creditRule", "title": "学分规则", "perm": "edu:credit",
        "pk": ("ruleId", "rule_id", "Long"),
        "fields": [
            ("deptId", "dept_id", "Long", "院系"),
            ("major", "major", "String", "专业"),
            ("courseType", "course_type", "String", "课程类型"),
            ("requiredCredit", "required_credit", "BigDecimal", "要求学分"),
        ],
        "search": ["deptId", "major", "courseType"],
        "required": ["major", "courseType"],
    },
    {
        "name": "EduScheduleAppeal", "path": "appeal", "title": "课程时间申诉", "perm": "edu:appeal",
        "pk": ("appealId", "appeal_id", "Long"),
        "fields": [
            ("openCourseId", "open_course_id", "Long", "开课ID"),
            ("teacherId", "teacher_id", "Long", "教师ID"),
            ("requestedTime", "requested_time", "String", "申请时间"),
            ("reason", "reason", "String", "原因"),
            ("auditStatus", "audit_status", "String", "审核状态"),
            ("adminComment", "admin_comment", "String", "审核意见"),
            ("processedBy", "processed_by", "String", "处理人"),
            ("processedTime", "processed_time", "Date", "处理时间"),
            ("courseName", "course_name", "String", "课程"),
            ("teacherName", "teacher_name", "String", "教师"),
            ("classroom", "classroom", "String", "教室"),
            ("timeSlot", "time_slot", "String", "原时间"),
        ],
        "db_fields": ["openCourseId", "teacherId", "requestedTime", "reason", "auditStatus", "adminComment", "processedBy", "processedTime"],
        "search": ["teacherId", "openCourseId", "auditStatus"],
        "required": ["openCourseId", "requestedTime", "reason"],
    },
    {
        "name": "EduTeachingNotice", "path": "notice", "title": "教学通知", "perm": "edu:notice",
        "pk": ("noticeId", "notice_id", "Long"),
        "fields": [
            ("openCourseId", "open_course_id", "Long", "开课ID"),
            ("teacherId", "teacher_id", "Long", "教师ID"),
            ("title", "title", "String", "标题"),
            ("content", "content", "String", "内容"),
            ("status", "status", "String", "状态"),
            ("courseName", "course_name", "String", "课程"),
            ("teacherName", "teacher_name", "String", "教师"),
        ],
        "db_fields": ["openCourseId", "teacherId", "title", "content", "status"],
        "search": ["openCourseId", "teacherId", "title", "status"],
        "required": ["title", "content"],
    },
]

primitive_imports = {
    "BigDecimal": "java.math.BigDecimal",
    "Date": "java.util.Date",
}

def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text.replace("\r\n", "\n"), encoding="utf-8")

def cap(s):
    return s[:1].upper() + s[1:]

def domain(e):
    all_fields = [(e["pk"][0], e["pk"][1], e["pk"][2], "主键")] + e["fields"]
    imports = sorted({primitive_imports[t] for _, _, t, _ in all_fields if t in primitive_imports})
    if "Date" in [f[2] for f in e["fields"]]:
        imports.append("com.fasterxml.jackson.annotation.JsonFormat")
    imports.append("com.ruoyi.common.annotation.Excel")
    imports.append("com.ruoyi.common.core.domain.BaseEntity")
    lines = [
        "package com.ruoyi.system.domain.edu;",
        "",
        *[f"import {i};" for i in imports],
        "",
        f"/** {e['title']}对象 */",
        f"public class {e['name']} extends BaseEntity",
        "{",
        "    private static final long serialVersionUID = 1L;",
        "",
    ]
    for prop, col, typ, comment in all_fields:
        if typ == "Date":
            lines.append('    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")')
        lines.append(f'    @Excel(name = "{comment}")')
        lines.append(f"    private {typ} {prop};")
        lines.append("")
    for prop, col, typ, comment in all_fields:
        lines += [
            f"    public {typ} get{cap(prop)}()",
            "    {",
            f"        return {prop};",
            "    }",
            "",
            f"    public void set{cap(prop)}({typ} {prop})",
            "    {",
            f"        this.{prop} = {prop};",
            "    }",
            "",
        ]
    lines.append("}")
    return "\n".join(lines) + "\n"

def mapper_java(e):
    n = e["name"]; pkp, _, pkt = e["pk"]
    return f"""package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.{n};

/** {e['title']}Mapper接口 */
public interface {n}Mapper
{{
    public List<{n}> select{n}List({n} {e['path']});

    public {n} select{n}ById({pkt} {pkp});

    public int insert{n}({n} {e['path']});

    public int update{n}({n} {e['path']});

    public int delete{n}ById({pkt} {pkp});

    public int delete{n}ByIds({pkt}[] {pkp}s);
{extra_mapper_methods(e)}
}}
"""

def extra_mapper_methods(e):
    n = e["name"]
    if n == "EduTerm":
        return "\n    public EduTerm selectCurrentTerm();\n"
    if n == "EduStudent":
        return "\n    public EduStudent selectEduStudentByUserId(Long userId);\n"
    if n == "EduTeacher":
        return "\n    public EduTeacher selectEduTeacherByUserId(Long userId);\n"
    if n == "EduOpenCourse":
        return """
    public List<EduOpenCourse> selectAvailableOpenCourseList(EduOpenCourse openCourse);

    public int countConflict(@Param("termId") Long termId, @Param("classroom") String classroom, @Param("teacherId") Long teacherId, @Param("timeSlot") String timeSlot, @Param("excludeId") Long excludeId);
"""
    if n == "EduSelection":
        return """
    public EduSelection selectActiveSelectionByStudentCourseTerm(@Param("studentId") Long studentId, @Param("courseId") Long courseId, @Param("termId") Long termId);

    public List<String> selectSelectedTimeSlots(@Param("studentId") Long studentId, @Param("termId") Long termId);

    public java.math.BigDecimal selectSelectedCredits(@Param("studentId") Long studentId, @Param("termId") Long termId);

    public int dropSelection(EduSelection selection);
"""
    if n == "EduGrade":
        return """
    public EduGrade selectEduGradeBySelectionId(Long selectionId);

    public int updateSubmitByOpenCourseId(@Param("openCourseId") Long openCourseId, @Param("isSubmitted") String isSubmitted, @Param("updateBy") String updateBy);

    public List<Map<String, Object>> callStudentTranscript(@Param("pStudentId") Long studentId, @Param("pTermId") Long termId);

    public List<Map<String, Object>> callCourseGradeDistribution(@Param("pOpenCourseId") Long openCourseId);
"""
    return ""

def service_java(e):
    n = e["name"]; iface = f"I{n}Service"; pkp, _, pkt = e["pk"]
    return f"""package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.{n};

/** {e['title']}Service接口 */
public interface {iface}
{{
    public List<{n}> select{n}List({n} {e['path']});

    public {n} select{n}ById({pkt} {pkp});

    public int insert{n}({n} {e['path']});

    public int update{n}({n} {e['path']});

    public int delete{n}ByIds({pkt}[] {pkp}s);

    public int delete{n}ById({pkt} {pkp});
{extra_service_methods(e)}
}}
"""

def extra_service_methods(e):
    n = e["name"]
    if n == "EduSelection":
        return """
    public List<com.ruoyi.system.domain.edu.EduOpenCourse> selectAvailableOpenCourseList(com.ruoyi.system.domain.edu.EduOpenCourse openCourse);

    public int selectCourse(Long openCourseId);

    public int dropSelection(Long selectionId);
"""
    if n == "EduGrade":
        return """
    public int inputGrade(EduGrade grade);

    public int submitByOpenCourseId(Long openCourseId);

    public int revokeGrade(Long gradeId);
"""
    if n == "EduScheduleAppeal":
        return """
    public int applyAppeal(EduScheduleAppeal appeal);

    public int auditAppeal(EduScheduleAppeal appeal);
"""
    if n == "EduTeachingNotice":
        return """
    public int publishNotice(EduTeachingNotice notice);

    public int revokeNotice(Long noticeId);
"""
    return ""

def service_impl(e):
    n = e["name"]; path = e["path"]; iface = f"I{n}Service"; pkp, _, pkt = e["pk"]
    return f"""package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.system.mapper.edu.{n}Mapper;
import com.ruoyi.system.domain.edu.{n};
import com.ruoyi.system.service.edu.{iface};

/** {e['title']}Service业务层处理 */
@Service
public class {n}ServiceImpl implements {iface}
{{
    @Autowired
    protected {n}Mapper {path}Mapper;

    @Override
    public List<{n}> select{n}List({n} {path})
    {{
        return {path}Mapper.select{n}List({path});
    }}

    @Override
    public {n} select{n}ById({pkt} {pkp})
    {{
        return {path}Mapper.select{n}ById({pkp});
    }}

    @Override
    public int insert{n}({n} {path})
    {{
        return {path}Mapper.insert{n}({path});
    }}

    @Override
    public int update{n}({n} {path})
    {{
        return {path}Mapper.update{n}({path});
    }}

    @Override
    public int delete{n}ByIds({pkt}[] {pkp}s)
    {{
        return {path}Mapper.delete{n}ByIds({pkp}s);
    }}

    @Override
    public int delete{n}ById({pkt} {pkp})
    {{
        return {path}Mapper.delete{n}ById({pkp});
    }}
}}
"""

def xml(e):
    n = e["name"]; pkp, pkc, pkt = e["pk"]; param = e["path"]
    fields = e["fields"]
    db_props = e.get("db_fields", [f[0] for f in fields])
    by_prop = {p: (p, c, t, cm) for p, c, t, cm in fields}
    db_fields = [by_prop[p] for p in db_props]
    result_lines = [f'        <id property="{pkp}" column="{pkc}" />']
    for p, c, t, cm in fields:
        result_lines.append(f'        <result property="{p}" column="{c}" />')
    base_cols = ", ".join([pkc] + [c for p, c, t, cm in db_fields] + ["create_by", "create_time", "update_by", "update_time", "remark"])
    table = camel_to_table(n)
    select_from = select_sql_for(e, base_cols)
    where_lines = []
    for p in e["search"]:
        c = by_prop.get(p, e["pk"])[1] if p != pkp else pkc
        op = "like concat('%', #{" + p + "}, '%')" if by_prop.get(p, (None, None, ""))[2] == "String" and p not in ("status", "isCurrent", "selectionOpen", "auditStatus", "isSubmitted", "scoreType", "courseType") else "= #{" + p + "}"
        suffix = f" and {p} != ''" if by_prop.get(p, (None, None, ""))[2] == "String" else ""
        where_lines.append(f'            <if test="{p} != null{suffix}"> and {c} {op}</if>')
    insert_cols = [pkc] + [c for _, c, _, _ in db_fields] + ["create_by", "create_time", "remark"]
    insert_vals = [f"#{{{pkp}}}"] + [f"#{{{p}}}" for p, _, _, _ in db_fields] + ["#{createBy}", "sysdate()", "#{remark}"]
    update_sets = [f"            <if test=\"{p} != null\">{c} = #{{{p}}},</if>" for p, c, _, _ in db_fields]
    return f"""<?xml version="1.0" encoding="UTF-8" ?>
<!DOCTYPE mapper PUBLIC "-//mybatis.org//DTD Mapper 3.0//EN" "http://mybatis.org/dtd/mybatis-3-mapper.dtd">
<mapper namespace="com.ruoyi.system.mapper.edu.{n}Mapper">
    <resultMap type="com.ruoyi.system.domain.edu.{n}" id="{n}Result">
{chr(10).join(result_lines)}
        <result property="createBy" column="create_by" />
        <result property="createTime" column="create_time" />
        <result property="updateBy" column="update_by" />
        <result property="updateTime" column="update_time" />
        <result property="remark" column="remark" />
    </resultMap>

    <sql id="select{n}Vo">
        {select_from}
    </sql>

    <select id="select{n}List" parameterType="com.ruoyi.system.domain.edu.{n}" resultMap="{n}Result">
        <include refid="select{n}Vo"/>
        <where>
{chr(10).join(where_lines)}
        </where>
        order by {pkc} desc
    </select>

    <select id="select{n}ById" parameterType="{pkt}" resultMap="{n}Result">
        <include refid="select{n}Vo"/>
        where t.{pkc} = #{{{pkp}}}
    </select>

    <insert id="insert{n}" parameterType="com.ruoyi.system.domain.edu.{n}" useGeneratedKeys="true" keyProperty="{pkp}">
        insert into {table} ({", ".join(insert_cols)})
        values ({", ".join(insert_vals)})
    </insert>

    <update id="update{n}" parameterType="com.ruoyi.system.domain.edu.{n}">
        update {table}
        <set>
{chr(10).join(update_sets)}
            <if test="updateBy != null">update_by = #{{updateBy}},</if>
            update_time = sysdate(),
            <if test="remark != null">remark = #{{remark}}</if>
        </set>
        where {pkc} = #{{{pkp}}}
    </update>

    <delete id="delete{n}ById" parameterType="{pkt}">
        delete from {table} where {pkc} = #{{{pkp}}}
    </delete>

    <delete id="delete{n}ByIds" parameterType="{pkt}">
        delete from {table} where {pkc} in
        <foreach item="{pkp}" collection="array" open="(" separator="," close=")">
            #{{{pkp}}}
        </foreach>
    </delete>
{extra_xml(e)}
</mapper>
"""

def camel_to_table(n):
    s = n[0].lower()
    for ch in n[1:]:
        if ch.isupper():
            s += "_" + ch.lower()
        else:
            s += ch
    return s

def select_sql_for(e, base_cols):
    n = e["name"]
    table = camel_to_table(n)
    if n == "EduOpenCourse":
        return """select t.open_course_id, t.term_id, t.course_id, t.teacher_id, t.classroom, t.time_slot, t.capacity, t.selected_count, t.status,
               t.create_by, t.create_time, t.update_by, t.update_time, t.remark,
               tm.term_name, c.course_code, c.course_name, c.credit, c.score_type, te.teacher_name
          from edu_open_course t
          left join edu_term tm on tm.term_id = t.term_id
          left join edu_course c on c.course_id = t.course_id
          left join edu_teacher te on te.teacher_id = t.teacher_id"""
    if n == "EduSelection":
        return """select t.selection_id, t.student_id, t.open_course_id, t.course_id, t.term_id, t.select_time, t.status,
               t.create_by, t.create_time, t.update_by, t.update_time, t.remark,
               s.student_no, s.student_name, tm.term_name, c.course_name, c.credit, te.teacher_name, oc.classroom, oc.time_slot,
               max(g.is_submitted) as is_submitted
          from edu_selection t
          left join edu_student s on s.student_id = t.student_id
          left join edu_term tm on tm.term_id = t.term_id
          left join edu_course c on c.course_id = t.course_id
          left join edu_open_course oc on oc.open_course_id = t.open_course_id
          left join edu_teacher te on te.teacher_id = oc.teacher_id
          left join edu_grade g on g.selection_id = t.selection_id"""
    if n == "EduGrade":
        return """select t.grade_id, t.selection_id, t.usual_score, t.final_score, t.total_score, t.makeup_score, t.effective_score,
               t.grade_level, t.grade_point, t.score_type, t.grade_mark, t.is_submitted,
               t.create_by, t.create_time, t.update_by, t.update_time, t.remark,
               s.student_no, s.student_name, c.course_name, te.teacher_name, sel.open_course_id, sel.term_id
          from edu_grade t
          left join edu_selection sel on sel.selection_id = t.selection_id
          left join edu_student s on s.student_id = sel.student_id
          left join edu_course c on c.course_id = sel.course_id
          left join edu_open_course oc on oc.open_course_id = sel.open_course_id
          left join edu_teacher te on te.teacher_id = oc.teacher_id"""
    if n == "EduScheduleAppeal":
        return """select t.appeal_id, t.open_course_id, t.teacher_id, t.requested_time, t.reason, t.audit_status, t.admin_comment, t.processed_by, t.processed_time,
               t.create_by, t.create_time, t.update_by, t.update_time, t.remark,
               c.course_name, te.teacher_name, oc.classroom, oc.time_slot
          from edu_schedule_appeal t
          left join edu_open_course oc on oc.open_course_id = t.open_course_id
          left join edu_course c on c.course_id = oc.course_id
          left join edu_teacher te on te.teacher_id = t.teacher_id"""
    if n == "EduTeachingNotice":
        return """select t.notice_id, t.open_course_id, t.teacher_id, t.title, t.content, t.status,
               t.create_by, t.create_time, t.update_by, t.update_time, t.remark,
               c.course_name, te.teacher_name
          from edu_teaching_notice t
          left join edu_open_course oc on oc.open_course_id = t.open_course_id
          left join edu_course c on c.course_id = oc.course_id
          left join edu_teacher te on te.teacher_id = t.teacher_id"""
    return f"select {base_cols} from {table} t"

def extra_xml(e):
    n = e["name"]
    if n == "EduTerm":
        return """
    <select id="selectCurrentTerm" resultMap="EduTermResult">
        <include refid="selectEduTermVo"/>
        where t.is_current = '1' and t.status = '0'
        limit 1
    </select>
"""
    if n == "EduStudent":
        return """
    <select id="selectEduStudentByUserId" parameterType="Long" resultMap="EduStudentResult">
        <include refid="selectEduStudentVo"/>
        where t.user_id = #{userId}
    </select>
"""
    if n == "EduTeacher":
        return """
    <select id="selectEduTeacherByUserId" parameterType="Long" resultMap="EduTeacherResult">
        <include refid="selectEduTeacherVo"/>
        where t.user_id = #{userId}
    </select>
"""
    if n == "EduOpenCourse":
        return """
    <select id="selectAvailableOpenCourseList" parameterType="com.ruoyi.system.domain.edu.EduOpenCourse" resultMap="EduOpenCourseResult">
        <include refid="selectEduOpenCourseVo"/>
        <where>
            and t.status = '0'
            <if test="termId != null">and t.term_id = #{termId}</if>
            <if test="courseName != null and courseName != ''">and c.course_name like concat('%', #{courseName}, '%')</if>
        </where>
        order by t.open_course_id desc
    </select>

    <select id="countConflict" resultType="int">
        select count(1) from edu_open_course
        where term_id = #{termId}
          and time_slot = #{timeSlot}
          and status = '0'
          and (classroom = #{classroom} or teacher_id = #{teacherId})
          <if test="excludeId != null">and open_course_id != #{excludeId}</if>
    </select>
"""
    if n == "EduSelection":
        return """
    <select id="selectEduSelectionList" parameterType="com.ruoyi.system.domain.edu.EduSelection" resultMap="EduSelectionResult">
        <include refid="selectEduSelectionVo"/>
        <where>
            <if test="studentId != null">and t.student_id = #{studentId}</if>
            <if test="termId != null">and t.term_id = #{termId}</if>
            <if test="courseId != null">and t.course_id = #{courseId}</if>
            <if test="openCourseId != null">and t.open_course_id = #{openCourseId}</if>
            <if test="status != null and status != ''">and t.status = #{status}</if>
        </where>
        group by t.selection_id
        order by t.selection_id desc
    </select>

    <select id="selectActiveSelectionByStudentCourseTerm" resultMap="EduSelectionResult">
        <include refid="selectEduSelectionVo"/>
        where t.student_id = #{studentId} and t.course_id = #{courseId} and t.term_id = #{termId} and t.status = '0'
        group by t.selection_id
        limit 1
    </select>

    <select id="selectSelectedTimeSlots" resultType="String">
        select oc.time_slot
          from edu_selection s
          join edu_open_course oc on oc.open_course_id = s.open_course_id
         where s.student_id = #{studentId} and s.term_id = #{termId} and s.status = '0'
    </select>

    <select id="selectSelectedCredits" resultType="java.math.BigDecimal">
        select coalesce(sum(c.credit), 0)
          from edu_selection s
          join edu_course c on c.course_id = s.course_id
         where s.student_id = #{studentId} and s.term_id = #{termId} and s.status = '0'
    </select>

    <update id="dropSelection" parameterType="com.ruoyi.system.domain.edu.EduSelection">
        update edu_selection
           set status = '1', update_by = #{updateBy}, update_time = sysdate()
         where selection_id = #{selectionId}
    </update>
"""
    if n == "EduGrade":
        return """
    <select id="selectEduGradeBySelectionId" parameterType="Long" resultMap="EduGradeResult">
        <include refid="selectEduGradeVo"/>
        where t.selection_id = #{selectionId}
    </select>

    <update id="updateSubmitByOpenCourseId">
        update edu_grade g
          join edu_selection s on s.selection_id = g.selection_id
           set g.is_submitted = #{isSubmitted}, g.update_by = #{updateBy}, g.update_time = sysdate()
         where s.open_course_id = #{openCourseId}
    </update>

    <select id="callStudentTranscript" statementType="CALLABLE" resultType="map">
        {CALL proc_student_transcript(#{pStudentId}, #{pTermId})}
    </select>

    <select id="callCourseGradeDistribution" statementType="CALLABLE" resultType="map">
        {CALL proc_course_grade_distribution(#{pOpenCourseId})}
    </select>
"""
    return ""

def controller(e):
    n=e["name"]; low=e["path"]; iface=f"I{n}Service"; pkp,_,pkt=e["pk"]; perm=e["perm"]; title=e["title"]
    return f"""package com.ruoyi.web.controller.edu;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.system.domain.edu.{n};
import com.ruoyi.system.service.edu.{iface};

/** {title}Controller */
@RestController
@RequestMapping("/edu/{low}")
public class {n}Controller extends BaseController
{{
    @Autowired
    private {iface} {low}Service;

    @PreAuthorize("@ss.hasPermi('{perm}:list')")
    @GetMapping("/list")
    public TableDataInfo list({n} {low})
    {{
        startPage();
        List<{n}> list = {low}Service.select{n}List({low});
        return getDataTable(list);
    }}

    @PreAuthorize("@ss.hasPermi('{perm}:list')")
    @GetMapping(value = "/{{{pkp}}}")
    public AjaxResult getInfo(@PathVariable {pkt} {pkp})
    {{
        return success({low}Service.select{n}ById({pkp}));
    }}

    @PreAuthorize("@ss.hasPermi('{perm}:add')")
    @Log(title = "{title}", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody {n} {low})
    {{
        {low}.setCreateBy(getUsername());
        return toAjax({low}Service.insert{n}({low}));
    }}

    @PreAuthorize("@ss.hasPermi('{perm}:edit')")
    @Log(title = "{title}", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody {n} {low})
    {{
        {low}.setUpdateBy(getUsername());
        return toAjax({low}Service.update{n}({low}));
    }}

    @PreAuthorize("@ss.hasPermi('{perm}:remove')")
    @Log(title = "{title}", businessType = BusinessType.DELETE)
    @DeleteMapping("/{{{pkp}s}}")
    public AjaxResult remove(@PathVariable {pkt}[] {pkp}s)
    {{
        return toAjax({low}Service.delete{n}ByIds({pkp}s));
    }}
}}
"""

def api_js(e):
    p=e["path"]; n=e["name"].replace("Edu",""); pk=e["pk"][0]
    return f"""import request from '@/utils/request'

export function list{n}(query) {{
  return request({{ url: '/edu/{p}/list', method: 'get', params: query }})
}}

export function get{n}({pk}) {{
  return request({{ url: '/edu/{p}/' + {pk}, method: 'get' }})
}}

export function add{n}(data) {{
  return request({{ url: '/edu/{p}', method: 'post', data }})
}}

export function update{n}(data) {{
  return request({{ url: '/edu/{p}', method: 'put', data }})
}}

export function del{n}({pk}) {{
  return request({{ url: '/edu/{p}/' + {pk}, method: 'delete' }})
}}
"""

def vue(e):
    p=e["path"]; n=e["name"].replace("Edu",""); title=e["title"]; pk=e["pk"][0]; perm=e["perm"]
    visible = [(e["pk"][0], e["pk"][1], e["pk"][2], "编号")] + [f for f in e["fields"] if f[0] in (e.get("db_fields") or [x[0] for x in e["fields"]])][:6]
    search = [f for f in e["fields"] if f[0] in e["search"]][:3]
    form_fields = [f for f in e["fields"] if f[0] in (e.get("db_fields") or [x[0] for x in e["fields"]])][:8]
    return f"""<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="88px">
{chr(10).join([f'''      <el-form-item label="{cm}" prop="{prop}">
        <el-input v-model="queryParams.{prop}" placeholder="请输入{cm}" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>''' for prop, col, typ, cm in search])}
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd" v-hasPermi="['{perm}:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="el-icon-edit" size="mini" :disabled="single" @click="handleUpdate" v-hasPermi="['{perm}:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="el-icon-delete" size="mini" :disabled="multiple" @click="handleDelete" v-hasPermi="['{perm}:remove']">删除</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="rows" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
{chr(10).join([f'      <el-table-column label="{cm}" align="center" prop="{prop}" />' for prop, col, typ, cm in visible])}
      <el-table-column label="创建时间" align="center" prop="createTime" width="180">
        <template slot-scope="scope"><span>{{{{ parseTime(scope.row.createTime) }}}}</span></template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)" v-hasPermi="['{perm}:edit']">修改</el-button>
          <el-button size="mini" type="text" icon="el-icon-delete" @click="handleDelete(scope.row)" v-hasPermi="['{perm}:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total>0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" :visible.sync="open" width="620px" append-to-body>
      <el-form ref="form" :model="form" label-width="100px">
{chr(10).join([f'''        <el-form-item label="{cm}" prop="{prop}">
          <el-input v-model="form.{prop}" placeholder="请输入{cm}" />
        </el-form-item>''' for prop, col, typ, cm in form_fields])}
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="cancel">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import {{ list{n}, get{n}, del{n}, add{n}, update{n} }} from '@/api/edu/{p}'

export default {{
  name: '{n}',
  data() {{
    return {{
      loading: true,
      ids: [],
      single: true,
      multiple: true,
      showSearch: true,
      total: 0,
      rows: [],
      title: '',
      open: false,
      queryParams: {{ pageNum: 1, pageSize: 10 }},
      form: {{}}
    }}
  }},
  created() {{ this.getList() }},
  methods: {{
    getList() {{
      this.loading = true
      list{n}(this.queryParams).then(response => {{
        this.rows = response.rows
        this.total = response.total
        this.loading = false
      }})
    }},
    cancel() {{ this.open = false; this.reset() }},
    reset() {{ this.form = {{}}; this.resetForm('form') }},
    handleQuery() {{ this.queryParams.pageNum = 1; this.getList() }},
    resetQuery() {{ this.resetForm('queryForm'); this.handleQuery() }},
    handleSelectionChange(selection) {{
      this.ids = selection.map(item => item.{pk})
      this.single = selection.length !== 1
      this.multiple = !selection.length
    }},
    handleAdd() {{ this.reset(); this.open = true; this.title = '添加{title}' }},
    handleUpdate(row) {{
      this.reset()
      const id = row.{pk} || this.ids
      get{n}(id).then(response => {{ this.form = response.data; this.open = true; this.title = '修改{title}' }})
    }},
    submitForm() {{
      if (this.form.{pk}) {{
        update{n}(this.form).then(() => {{ this.$modal.msgSuccess('修改成功'); this.open = false; this.getList() }})
      }} else {{
        add{n}(this.form).then(() => {{ this.$modal.msgSuccess('新增成功'); this.open = false; this.getList() }})
      }}
    }},
    handleDelete(row) {{
      const ids = row.{pk} || this.ids
      this.$modal.confirm('是否确认删除{title}编号为\"' + ids + '\"的数据项？').then(() => del{n}(ids)).then(() => {{
        this.getList()
        this.$modal.msgSuccess('删除成功')
      }}).catch(() => {{}})
    }}
  }}
}}
</script>
"""

for e in entities:
    write(JAVA_BASE / f"domain/edu/{e['name']}.java", domain(e))
    write(JAVA_BASE / f"mapper/edu/{e['name']}Mapper.java", mapper_java(e))
    write(JAVA_BASE / f"service/edu/I{e['name']}Service.java", service_java(e))
    write(JAVA_BASE / f"service/edu/impl/{e['name']}ServiceImpl.java", service_impl(e))
    write(XML_BASE / f"{e['name']}Mapper.xml", xml(e))
    if e["name"] not in {"EduSelection", "EduGrade", "EduScheduleAppeal", "EduTeachingNotice"}:
        write(ADMIN_BASE / f"{e['name']}Controller.java", controller(e))
    write(UI_API / f"{e['path']}.js", api_js(e))
    if e["name"] not in {"EduSelection", "EduGrade", "EduScheduleAppeal", "EduTeachingNotice"}:
        write(UI_VIEW / f"{e['path']}/index.vue", vue(e))

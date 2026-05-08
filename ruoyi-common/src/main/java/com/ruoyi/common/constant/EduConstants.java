package com.ruoyi.common.constant;

/**
 * 教务系统常量信息
 *
 * @author ruoyi
 */
public class EduConstants
{
    /** 选课状态 - 正常 */
    public static final String SELECTION_STATUS_ACTIVE = "0";

    /** 选课状态 - 已退课 */
    public static final String SELECTION_STATUS_DROPPED = "1";

    /** 成绩提交状态 - 未提交 */
    public static final String GRADE_NOT_SUBMITTED = "0";

    /** 成绩提交状态 - 已提交 */
    public static final String GRADE_SUBMITTED = "1";

    /** 申诉状态 - 待处理 */
    public static final String APPEAL_STATUS_PENDING = "PENDING";

    /** 申诉状态 - 已通过 */
    public static final String APPEAL_STATUS_APPROVED = "APPROVED";

    /** 申诉状态 - 已拒绝 */
    public static final String APPEAL_STATUS_REJECTED = "REJECTED";

    /** 通用状态 - 正常 */
    public static final String STATUS_NORMAL = "0";

    /** 通用状态 - 停用 */
    public static final String STATUS_DISABLED = "1";

    /** 选课开放状态 - 开放 */
    public static final String SELECTION_OPEN = "1";

    /** 选课开放状态 - 关闭 */
    public static final String SELECTION_CLOSED = "0";

    /** 计分制 - 百分制 */
    public static final String SCORE_TYPE_PERCENTAGE = "百分制";

    /** 计分制 - 等级制 */
    public static final String SCORE_TYPE_GRADE = "等级制";

    /** 计分制 - 二级制 */
    public static final String SCORE_TYPE_BINARY = "二级制";
}

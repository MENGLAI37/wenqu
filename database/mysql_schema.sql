-- ============================================================
-- 电厂数据智能查询助手 - MySQL 本地演示数据库
-- 涵盖：机组发电量 + 市场营销 + 设备运维 + 组织架构
-- ============================================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS power_plant_demo
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

USE power_plant_demo;

-- ============================================================
-- 1. 组织架构模块
-- ============================================================

CREATE TABLE departments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    dept_code VARCHAR(20) NOT NULL UNIQUE COMMENT '部门编码',
    dept_name VARCHAR(50) NOT NULL COMMENT '部门名称',
    parent_id INT DEFAULT NULL COMMENT '上级部门ID',
    dept_type VARCHAR(20) COMMENT '部门类型(生产/营销/运维/管理)',
    area VARCHAR(50) COMMENT '区域',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT,
    emp_code VARCHAR(20) NOT NULL UNIQUE COMMENT '员工编码',
    emp_name VARCHAR(50) NOT NULL COMMENT '员工姓名',
    dept_id INT COMMENT '所属部门ID',
    position VARCHAR(30) COMMENT '岗位',
    phone VARCHAR(20) COMMENT '电话',
    email VARCHAR(50) COMMENT '邮箱',
    status VARCHAR(10) DEFAULT '在职' COMMENT '状态(在职/离职)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

-- ============================================================
-- 2. 机组发电量统计模块
-- ============================================================

CREATE TABLE units (
    id INT PRIMARY KEY AUTO_INCREMENT,
    unit_code VARCHAR(20) NOT NULL UNIQUE COMMENT '机组编码',
    unit_name VARCHAR(50) NOT NULL COMMENT '机组名称',
    unit_type VARCHAR(20) COMMENT '机组类型(火电/水电/风电/光伏)',
    capacity DECIMAL(10,2) COMMENT '装机容量(MW)',
    rated_power DECIMAL(10,2) COMMENT '额定功率(MW)',
    manufacturer VARCHAR(50) COMMENT '制造商',
    host_number VARCHAR(30) COMMENT '主机编号',
    install_date DATE COMMENT '投运日期',
    location VARCHAR(50) COMMENT '位置',
    status VARCHAR(20) DEFAULT '运行' COMMENT '运行状态(运行/停机/检修)',
    dept_id INT COMMENT '所属部门ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE power_daily (
    id INT PRIMARY KEY AUTO_INCREMENT,
    unit_id INT NOT NULL COMMENT '机组ID',
    stat_date DATE NOT NULL COMMENT '统计日期',
    power_generation DECIMAL(12,2) COMMENT '发电量(MWh)',
    power_consumption DECIMAL(12,2) COMMENT '用电量(MWh)',
    peak_power DECIMAL(10,2) COMMENT '峰值功率(MW)',
    avg_power DECIMAL(10,2) COMMENT '平均功率(MW)',
    running_hours DECIMAL(6,2) COMMENT '运行小时数',
    load_rate DECIMAL(5,2) COMMENT '负荷率(%)',
    plan_id INT COMMENT '关联发电计划ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT,
    UNIQUE KEY uk_unit_date (unit_id, stat_date)
);

CREATE TABLE power_plan (
    id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(50) COMMENT '计划名称',
    unit_id INT NOT NULL COMMENT '机组ID',
    plan_month DATE COMMENT '计划月份',
    plan_power DECIMAL(12,2) COMMENT '计划发电量(MWh)',
    plan_hours DECIMAL(6,2) COMMENT '计划运行小时',
    plan_load_rate DECIMAL(5,2) COMMENT '计划负荷率(%)',
    actual_power DECIMAL(12,2) COMMENT '实际发电量',
    completion_rate DECIMAL(5,2) COMMENT '完成率(%)',
    status VARCHAR(20) DEFAULT '执行中' COMMENT '计划状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE unit_status_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    unit_id INT NOT NULL COMMENT '机组ID',
    status_time DATETIME NOT NULL COMMENT '状态变更时间',
    old_status VARCHAR(20) COMMENT '原状态',
    new_status VARCHAR(20) COMMENT '新状态',
    reason VARCHAR(100) COMMENT '变更原因',
    operator_id INT COMMENT '操作人员ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

-- ============================================================
-- 3. 市场营销模块
-- ============================================================

CREATE TABLE customers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_code VARCHAR(20) NOT NULL UNIQUE COMMENT '客户编码',
    customer_name VARCHAR(80) NOT NULL COMMENT '客户名称',
    customer_type VARCHAR(20) COMMENT '客户类型(工业/商业/居民)',
    contact_person VARCHAR(30) COMMENT '联系人',
    contact_phone VARCHAR(20) COMMENT '联系电话',
    address VARCHAR(200) COMMENT '地址',
    region VARCHAR(50) COMMENT '区域',
    contract_count INT DEFAULT 0 COMMENT '合同数量',
    total_purchase DECIMAL(12,2) DEFAULT 0 COMMENT '累计购电量(MWh)',
    status VARCHAR(10) DEFAULT '活跃' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE contracts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    contract_no VARCHAR(30) NOT NULL UNIQUE COMMENT '合同编号',
    contract_name VARCHAR(80) COMMENT '合同名称',
    customer_id INT NOT NULL COMMENT '客户ID',
    start_date DATE COMMENT '开始日期',
    end_date DATE COMMENT '结束日期',
    contract_power DECIMAL(12,2) COMMENT '合同电量(MWh)',
    unit_price DECIMAL(8,4) COMMENT '电价(元/MWh)',
    total_amount DECIMAL(14,2) COMMENT '合同金额(元)',
    payment_method VARCHAR(20) COMMENT '付款方式',
    status VARCHAR(20) DEFAULT '执行中' COMMENT '合同状态',
    signer_id INT COMMENT '签订人ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE electricity_prices (
    id INT PRIMARY KEY AUTO_INCREMENT,
    price_name VARCHAR(50) COMMENT '价格方案名称',
    price_type VARCHAR(20) COMMENT '类型(峰/平/谷/尖)',
    start_time TIME COMMENT '开始时间',
    end_time TIME COMMENT '结束时间',
    unit_price DECIMAL(8,4) COMMENT '单价(元/MWh)',
    effective_date DATE COMMENT '生效日期',
    expiry_date DATE COMMENT '失效日期',
    region VARCHAR(50) COMMENT '适用区域',
    customer_type VARCHAR(20) COMMENT '适用客户类型',
    status VARCHAR(10) DEFAULT '生效' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE sales_records (
    id INT PRIMARY KEY AUTO_INCREMENT,
    sale_date DATE NOT NULL COMMENT '销售日期',
    customer_id INT COMMENT '客户ID',
    contract_id INT COMMENT '合同ID',
    unit_id INT COMMENT '机组ID',
    sale_power DECIMAL(12,2) COMMENT '销售电量(MWh)',
    unit_price DECIMAL(8,4) COMMENT '单价(元/MWh)',
    total_amount DECIMAL(14,2) COMMENT '总金额(元)',
    peak_power DECIMAL(12,2) COMMENT '峰时电量',
    valley_power DECIMAL(12,2) COMMENT '谷时电量',
    payment_status VARCHAR(20) DEFAULT '待付款' COMMENT '付款状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

-- ============================================================
-- 4. 设备运维模块
-- ============================================================

CREATE TABLE equipment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    equip_code VARCHAR(30) NOT NULL UNIQUE COMMENT '设备编码',
    equip_name VARCHAR(80) NOT NULL COMMENT '设备名称',
    equip_type VARCHAR(30) COMMENT '设备类型(主机/辅机/变压器/开关)',
    unit_id INT COMMENT '所属机组ID',
    model VARCHAR(50) COMMENT '型号',
    manufacturer VARCHAR(50) COMMENT '制造商',
    install_date DATE COMMENT '安装日期',
    rated_capacity DECIMAL(10,2) COMMENT '额定容量',
    rated_voltage DECIMAL(10,2) COMMENT '额定电压',
    running_years INT COMMENT '运行年限',
    status VARCHAR(20) DEFAULT '正常' COMMENT '状态(正常/故障/检修)',
    location VARCHAR(50) COMMENT '安装位置',
    dept_id INT COMMENT '责任部门',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE maintenance_plan (
    id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(80) COMMENT '检修计划名称',
    plan_type VARCHAR(20) COMMENT '检修类型(大修/小修/临修)',
    unit_id INT COMMENT '机组ID',
    equip_id INT COMMENT '设备ID',
    plan_start_date DATE COMMENT '计划开始日期',
    plan_end_date DATE COMMENT '计划结束日期',
    plan_duration INT COMMENT '计划工期(天)',
    plan_budget DECIMAL(14,2) COMMENT '计划预算(元)',
    maintenance_content TEXT COMMENT '检修内容',
    status VARCHAR(20) DEFAULT '计划中' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE maintenance_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    plan_id INT COMMENT '检修计划ID',
    unit_id INT COMMENT '机组ID',
    equip_id INT COMMENT '设备ID',
    log_date DATE COMMENT '检修日期',
    start_time DATETIME COMMENT '开始时间',
    end_time DATETIME COMMENT '结束时间',
    actual_duration DECIMAL(6,2) COMMENT '实际用时(小时)',
    maintenance_type VARCHAR(20) COMMENT '检修类型',
    maintenance_items TEXT COMMENT '检修项目',
    maintenance_result VARCHAR(20) COMMENT '检修结果(完成/部分完成/未完成)',
    cost DECIMAL(14,2) COMMENT '费用',
    operator_id INT COMMENT '检修人员ID',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE fault_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fault_time DATETIME NOT NULL COMMENT '故障发生时间',
    unit_id INT COMMENT '机组ID',
    equip_id INT COMMENT '设备ID',
    fault_type VARCHAR(30) COMMENT '故障类型',
    fault_level VARCHAR(10) COMMENT '故障等级(轻微/一般/严重)',
    fault_desc TEXT COMMENT '故障描述',
    fault_reason TEXT COMMENT '故障原因',
    repair_time DATETIME COMMENT '修复时间',
    repair_duration DECIMAL(6,2) COMMENT '修复用时(小时)',
    repair_cost DECIMAL(14,2) COMMENT '修复费用',
    repair_method TEXT COMMENT '修复方式',
    operator_id INT COMMENT '处理人员ID',
    status VARCHAR(20) DEFAULT '已处理' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE spare_parts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    part_code VARCHAR(30) NOT NULL UNIQUE COMMENT '备件编码',
    part_name VARCHAR(80) NOT NULL COMMENT '备件名称',
    part_type VARCHAR(30) COMMENT '备件类型',
    equip_type VARCHAR(30) COMMENT '适用设备类型',
    model VARCHAR(50) COMMENT '型号规格',
    manufacturer VARCHAR(50) COMMENT '制造商',
    unit_price DECIMAL(10,2) COMMENT '单价(元)',
    stock_qty INT COMMENT '库存数量',
    min_stock INT COMMENT '最小库存',
    max_stock INT COMMENT '最大库存',
    location VARCHAR(50) COMMENT '存放位置',
    status VARCHAR(20) DEFAULT '充足' COMMENT '状态(充足/预警/短缺)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

CREATE TABLE spare_usage (
    id INT PRIMARY KEY AUTO_INCREMENT,
    part_id INT COMMENT '备件ID',
    usage_date DATE COMMENT '使用日期',
    usage_qty INT COMMENT '使用数量',
    equip_id INT COMMENT '使用设备ID',
    fault_id INT COMMENT '关联故障ID',
    usage_type VARCHAR(20) COMMENT '类型(领用/归还/报废)',
    operator_id INT COMMENT '领用人ID',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

-- ============================================================
-- 5. 通知公告模块
-- ============================================================

CREATE TABLE announcements (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL COMMENT '标题',
    content TEXT COMMENT '内容',
    announce_type VARCHAR(20) COMMENT '类型(通知/公告/预警)',
    priority VARCHAR(10) DEFAULT '普通' COMMENT '优先级(紧急/重要/普通)',
    publish_time DATETIME COMMENT '发布时间',
    expire_time DATETIME COMMENT '失效时间',
    publisher_id INT COMMENT '发布人ID',
    status VARCHAR(10) DEFAULT '已发布' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_user_id INT,
    update_user_id INT
);

-- ============================================================
-- 6. 系统配置表（用于多数据库类型识别）
-- ============================================================

CREATE TABLE db_config (
    id INT PRIMARY KEY AUTO_INCREMENT,
    config_key VARCHAR(50) NOT NULL UNIQUE,
    config_value VARCHAR(100),
    config_desc VARCHAR(200),
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO db_config (id, config_key, config_value, config_desc) VALUES
(1, 'db_type', 'mysql', '数据库类型标识'),
(2, 'db_version', '8.0', '数据库版本'),
(3, 'project_name', 'power_plant_demo', '项目名称');
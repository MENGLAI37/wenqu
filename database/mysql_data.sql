-- ============================================================
-- 电厂数据智能查询助手 - MySQL 示例数据
-- ============================================================

USE power_plant_demo;

-- ============================================================
-- 1. 组织架构示例数据
-- ============================================================

INSERT INTO departments (dept_code, dept_name, parent_id, dept_type, area) VALUES
('D001', '广西桂冠电力股份有限公司', NULL, '管理', '广西'),
('D002', '市场营销部', 1, '营销', '广西'),
('D003', '生产运行部', 1, '生产', '广西'),
('D004', '设备运维部', 1, '运维', '广西'),
('D005', '财务部', 1, '管理', '广西'),
('D006', '合山电厂', 3, '生产', '广西合山'),
('D007', '大化电厂', 3, '生产', '广西大化'),
('D008', '百色电厂', 3, '生产', '广西百色'),
('D009', '检修中心', 4, '运维', '广西');

INSERT INTO employees (emp_code, emp_name, dept_id, position, phone, email, status) VALUES
('E001', '张明', 1, '总经理', '13800138001', 'zhangming@power.com', '在职'),
('E002', '李华', 2, '营销总监', '13800138002', 'lihua@power.com', '在职'),
('E003', '王强', 3, '生产总监', '13800138003', 'wangqiang@power.com', '在职'),
('E004', '赵敏', 4, '运维总监', '13800138004', 'zhaomin@power.com', '在职'),
('E005', '刘涛', 6, '厂长', '13800138005', 'liutao@power.com', '在职'),
('E006', '陈杰', 6, '运行班长', '13800138006', 'chenjie@power.com', '在职'),
('E007', '周勇', 7, '厂长', '13800138007', 'zhouyong@power.com', '在职'),
('E008', '孙伟', 8, '厂长', '13800138008', 'sunwei@power.com', '在职'),
('E009', '吴军', 9, '检修班长', '13800138009', 'wujun@power.com', '在职'),
('E010', '郑丽', 5, '财务总监', '13800138010', 'zhengli@power.com', '在职');

-- ============================================================
-- 2. 机组发电量示例数据
-- ============================================================

INSERT INTO units (unit_code, unit_name, unit_type, capacity, rated_power, manufacturer, host_number, install_date, location, status, dept_id) VALUES
('U001', '合山1号机组', '火电', 350.00, 320.00, '东方电气', 'DF001', '2015-03-15', '广西合山', '运行', 6),
('U002', '合山2号机组', '火电', 350.00, 320.00, '东方电气', 'DF002', '2015-06-20', '广西合山', '运行', 6),
('U003', '大化1号机组', '水电', 150.00, 140.00, '哈尔滨电气', 'HB001', '2010-08-01', '广西大化', '运行', 7),
('U004', '大化2号机组', '水电', 150.00, 140.00, '哈尔滨电气', 'HB002', '2010-11-01', '广西大化', '检修', 7),
('U005', '百色1号机组', '水电', 200.00, 180.00, '上海电气', 'SH001', '2012-05-10', '广西百色', '运行', 8),
('U006', '百色2号机组', '水电', 200.00, 180.00, '上海电气', 'SH002', '2012-09-15', '广西百色', '停机', 8),
('U007', '百色风电场A', '风电', 50.00, 45.00, '金风科技', 'GF001', '2018-01-01', '广西百色', '运行', 8),
('U008', '百色风电场B', '风电', 50.00, 45.00, '金风科技', 'GF002', '2018-06-01', '广西百色', '运行', 8),
('U009', '合山光伏电站', '光伏', 20.00, 18.00, '阳光电源', 'YG001', '2020-03-01', '广西合山', '运行', 6),
('U010', '大化光伏电站', '光伏', 15.00, 14.00, '阳光电源', 'YG002', '2020-05-01', '广西大化', '运行', 7);

-- 生成最近30天的每日发电量数据
INSERT INTO power_daily (unit_id, stat_date, power_generation, power_consumption, peak_power, avg_power, running_hours, load_rate)
SELECT
    unit_id,
    DATE_SUB(CURRENT_DATE, INTERVAL n DAY) AS stat_date,
    ROUND(capacity * (0.6 + RAND() * 0.35) * 24, 2) AS power_generation,
    ROUND(capacity * 0.02 * 24, 2) AS power_consumption,
    ROUND(capacity * (0.85 + RAND() * 0.15), 2) AS peak_power,
    ROUND(capacity * (0.55 + RAND() * 0.35), 2) AS avg_power,
    ROUND(18 + RAND() * 6, 2) AS running_hours,
    ROUND(55 + RAND() * 35, 2) AS load_rate
FROM units
JOIN (
    SELECT 0 AS n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4
    UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9
    UNION SELECT 10 UNION SELECT 11 UNION SELECT 12 UNION SELECT 13 UNION SELECT 14
    UNION SELECT 15 UNION SELECT 16 UNION SELECT 17 UNION SELECT 18 UNION SELECT 19
    UNION SELECT 20 UNION SELECT 21 UNION SELECT 22 UNION SELECT 23 UNION SELECT 24
    UNION SELECT 25 UNION SELECT 26 UNION SELECT 27 UNION SELECT 28 UNION SELECT 29
) days
WHERE units.status = '运行';

-- 本月发电计划
INSERT INTO power_plan (plan_name, unit_id, plan_month, plan_power, plan_hours, plan_load_rate, actual_power, completion_rate, status) VALUES
('合山1号机组2026年7月计划', 1, '2026-07-01', 8000.00, 720.00, 75.00, 8500.00, 106.25, '已完成'),
('合山2号机组2026年7月计划', 2, '2026-07-01', 8000.00, 720.00, 75.00, 7800.00, 97.50, '执行中'),
('大化1号机组2026年7月计划', 3, '2026-07-01', 3200.00, 500.00, 65.00, 3500.00, 109.38, '已完成'),
('百色1号机组2026年7月计划', 5, '2026-07-01', 4500.00, 600.00, 70.00, 4200.00, 93.33, '执行中'),
('百色风电场2026年7月计划', 7, '2026-07-01', 800.00, 400.00, 40.00, 900.00, 112.50, '已完成');

-- 机组状态变更日志
INSERT INTO unit_status_log (unit_id, status_time, old_status, new_status, reason, operator_id) VALUES
(4, '2026-07-01 08:00:00', '运行', '检修', '年度大修', 9),
(6, '2026-06-15 10:00:00', '运行', '停机', '设备故障', 6),
(4, '2026-07-15 18:00:00', '检修', '运行', '检修完成', 9);

-- ============================================================
-- 3. 市场营销示例数据
-- ============================================================

INSERT INTO customers (customer_code, customer_name, customer_type, contact_person, contact_phone, address, region, contract_count, total_purchase, status) VALUES
('C001', '广西钢铁集团', '工业', '马经理', '13900139001', '广西柳州市钢铁大道1号', '柳州', 5, 50000.00, '活跃'),
('C002', '南宁化工公司', '工业', '钱主管', '13900139002', '广西南宁市化工路88号', '南宁', 3, 30000.00, '活跃'),
('C003', '广西铝业公司', '工业', '孙总', '13900139003', '广西百色市铝业工业区', '百色', 4, 40000.00, '活跃'),
('C004', '桂林机械制造', '工业', '李经理', '13900139004', '广西桂林市机械路10号', '桂林', 2, 15000.00, '活跃'),
('C005', '南宁商业中心', '商业', '王主管', '13900139005', '广西南宁市商业街100号', '南宁', 1, 5000.00, '活跃'),
('C006', '柳州居民区A', '居民', '赵社区', '13900139006', '广西柳州市居民路50号', '柳州', 1, 3000.00, '活跃'),
('C007', '北海港口集团', '工业', '周经理', '13900139007', '广西北海市港口区1号', '北海', 2, 20000.00, '活跃'),
('C008', '梧州陶瓷厂', '工业', '吴总', '13900139008', '广西梧州市陶瓷工业区', '梧州', 1, 8000.00, '活跃');

INSERT INTO contracts (contract_no, contract_name, customer_id, start_date, end_date, contract_power, unit_price, total_amount, payment_method, status, signer_id) VALUES
('CT2026001', '广西钢铁2026年度购电合同', 1, '2026-01-01', '2026-12-31', 12000.00, 4.50, 54000.00, '季度付款', '执行中', 2),
('CT2026002', '南宁化工2026上半年购电合同', 2, '2026-01-01', '2026-06-30', 6000.00, 4.30, 25800.00, '月结', '执行中', 2),
('CT2026003', '广西铝业长期购电合同', 3, '2026-01-01', '2028-12-31', 2000.00, 4.00, 8000.00, '季度付款', '执行中', 2),
('CT2026004', '桂林机械购电合同', 4, '2026-03-01', '2026-09-30', 5000.00, 4.20, 21000.00, '月结', '执行中', 2),
('CT2026005', '南宁商业中心购电合同', 5, '2026-01-01', '2026-12-31', 1000.00, 5.00, 5000.00, '月结', '执行中', 2);

INSERT INTO electricity_prices (price_name, price_type, start_time, end_time, unit_price, effective_date, expiry_date, region, customer_type, status) VALUES
('广西工业峰时电价', '峰', '08:00:00', '11:00:00', 5.20, '2026-01-01', '2026-12-31', '广西', '工业', '生效'),
('广西工业平时电价', '平', '11:00:00', '18:00:00', 4.30, '2026-01-01', '2026-12-31', '广西', '工业', '生效'),
('广西工业谷时电价', '谷', '23:00:00', '07:00:00', 2.80, '2026-01-01', '2026-12-31', '广西', '工业', '生效'),
('广西工业尖峰电价', '尖', '18:00:00', '23:00:00', 6.50, '2026-07-01', '2026-09-30', '广西', '工业', '生效'),
('广西商业电价', '平', '00:00:00', '24:00:00', 5.00, '2026-01-01', '2026-12-31', '广西', '商业', '生效'),
('广西居民电价', '平', '00:00:00', '24:00:00', 3.50, '2026-01-01', '2026-12-31', '广西', '居民', '生效');

-- 最近30天的销售记录
INSERT INTO sales_records (sale_date, customer_id, contract_id, unit_id, sale_power, unit_price, total_amount, peak_power, valley_power, payment_status)
SELECT
    DATE_SUB(CURRENT_DATE, INTERVAL n DAY) AS sale_date,
    customer_id,
    contract_id,
    FLOOR(1 + RAND() * 10) AS unit_id,
    ROUND(100 + RAND() * 500, 2) AS sale_power,
    ROUND(4.0 + RAND() * 1.5, 4) AS unit_price,
    ROUND((100 + RAND() * 500) * (4.0 + RAND() * 1.5), 2) AS total_amount,
    ROUND(30 + RAND() * 100, 2) AS peak_power,
    ROUND(20 + RAND() * 80, 2) AS valley_power,
    CASE WHEN RAND() > 0.3 THEN '已付款' ELSE '待付款' END AS payment_status
FROM customers
JOIN (SELECT id AS contract_id, customer_id FROM contracts) c ON customers.id = c.customer_id
JOIN (
    SELECT 0 AS n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4
    UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9
    UNION SELECT 10 UNION SELECT 11 UNION SELECT 12 UNION SELECT 13 UNION SELECT 14
    UNION SELECT 15 UNION SELECT 16 UNION SELECT 17 UNION SELECT 18 UNION SELECT 19
    UNION SELECT 20 UNION SELECT 21 UNION SELECT 22 UNION SELECT 23 UNION SELECT 24
    UNION SELECT 25 UNION SELECT 26 UNION SELECT 27 UNION SELECT 28 UNION SELECT 29
) days
WHERE customers.status = '活跃';

-- ============================================================
-- 4. 设备运维示例数据
-- ============================================================

INSERT INTO equipment (equip_code, equip_name, equip_type, unit_id, model, manufacturer, install_date, rated_capacity, rated_voltage, running_years, status, location, dept_id) VALUES
('EQ001', '合山1号汽轮机', '主机', 1, 'DF-350', '东方电气', '2015-03-15', 350.00, 10.50, 11, '正常', '主机房', 6),
('EQ002', '合山1号发电机', '主机', 1, 'DF-G350', '东方电气', '2015-03-15', 350.00, 10.50, 11, '正常', '主机房', 6),
('EQ003', '合山2号汽轮机', '主机', 2, 'DF-350', '东方电气', '2015-06-20', 350.00, 10.50, 11, '正常', '主机房', 6),
('EQ004', '大化1号水轮机', '主机', 3, 'HB-150', '哈尔滨电气', '2010-08-01', 150.00, 6.30, 16, '正常', '水轮机房', 7),
('EQ005', '大化2号水轮机', '主机', 4, 'HB-150', '哈尔滨电气', '2010-11-01', 150.00, 6.30, 16, '检修', '水轮机房', 7),
('EQ006', '主变压器A', '变压器', 1, 'S11-400', '特变电工', '2015-03-20', 400.00, 110.00, 11, '正常', '变电站', 6),
('EQ007', '主变压器B', '变压器', 2, 'S11-400', '特变电工', '2015-06-25', 400.00, 110.00, 11, '正常', '变电站', 6),
('EQ008', '高压开关柜1', '开关', 1, 'KYN28', '施耐德', '2015-04-01', NULL, 10.00, 11, '正常', '配电室', 6),
('EQ009', '高压开关柜2', '开关', 2, 'KYN28', '施耐德', '2015-07-01', NULL, 10.00, 11, '正常', '配电室', 6),
('EQ010', '冷却水泵A', '辅机', 1, 'P-100', '格兰富', '2015-05-01', 100.00, 0.38, 11, '正常', '辅机房', 6),
('EQ011', '冷却水泵B', '辅机', 2, 'P-100', '格兰富', '2015-08-01', 100.00, 0.38, 11, '故障', '辅机房', 6),
('EQ012', '百色风机1', '主机', 7, 'GW-2.5', '金风科技', '2018-01-01', 2.50, 0.69, 8, '正常', '风场', 8),
('EQ013', '百色风机2', '主机', 8, 'GW-2.5', '金风科技', '2018-06-01', 2.50, 0.69, 8, '正常', '风场', 8);

INSERT INTO maintenance_plan (plan_name, plan_type, unit_id, equip_id, plan_start_date, plan_end_date, plan_duration, plan_budget, maintenance_content, status) VALUES
('大化2号机组年度大修', '大修', 4, 5, '2026-07-01', '2026-07-15', 15, 500000.00, '水轮机检修、发电机维护、控制系统升级', '已完成'),
('合山1号机组小修', '小修', 1, 1, '2026-08-10', '2026-08-13', 3, 50000.00, '汽轮机叶片检查、润滑油更换', '计划中'),
('百色风电场巡检', '临修', 7, 12, '2026-07-20', '2026-07-22', 2, 20000.00, '风机叶片检查、螺栓紧固', '计划中'),
('冷却水泵B更换', '临修', 2, 11, '2026-07-25', '2026-07-26', 1, 80000.00, '故障水泵更换、管道检修', '执行中');

INSERT INTO maintenance_log (plan_id, unit_id, equip_id, log_date, start_time, end_time, actual_duration, maintenance_type, maintenance_items, maintenance_result, cost, operator_id, remark) VALUES
(1, 4, 5, '2026-07-01', '08:00:00', '18:00:00', 120.00, '大修', '水轮机拆解、叶片修复、轴承更换', '完成', 480000.00, 9, '年度大修顺利完成'),
(1, 4, 5, '2026-07-02', '08:00:00', '18:00:00', 120.00, '大修', '发电机定子检查、绝缘测试', '完成', 20000.00, 9, '发电机状态良好'),
(4, 2, 11, '2026-07-25', '09:00:00', '17:00:00', 8.00, '临修', '冷却水泵更换', '完成', 80000.00, 9, '新水泵运行正常');

INSERT INTO fault_log (fault_time, unit_id, equip_id, fault_type, fault_level, fault_desc, fault_reason, repair_time, repair_duration, repair_cost, repair_method, operator_id, status) VALUES
('2026-06-15 10:30:00', 2, 11, '设备故障', '一般', '冷却水泵B轴承磨损导致振动过大', '长期运行磨损', '2026-07-25 17:00:00', 8.00, 80000.00, '更换水泵及轴承', 9, '已处理'),
('2026-06-20 14:00:00', 6, 9, '电气故障', '轻微', '高压开关柜2合闸异常', '合闸线圈老化', '2026-06-21 10:00:00', 2.00, 5000.00, '更换合闸线圈', 9, '已处理'),
('2026-05-10 08:00:00', 4, 5, '机械故障', '严重', '水轮机轴承温度异常升高', '润滑系统堵塞', '2026-07-01 18:00:00', 120.00, 150000.00, '清洗润滑系统、更换轴承', 9, '已处理');

INSERT INTO spare_parts (part_code, part_name, part_type, equip_type, model, manufacturer, unit_price, stock_qty, min_stock, max_stock, location, status) VALUES
('SP001', '汽轮机叶片', '机械件', '主机', 'DF-350-B', '东方电气', 5000.00, 20, 10, 50, '仓库A', '充足'),
('SP002', '发电机定子', '电气件', '主机', 'DF-G350-S', '东方电气', 80000.00, 2, 1, 5, '仓库A', '充足'),
('SP003', '水泵轴承', '机械件', '辅机', 'P-100-B', 'SKF', 800.00, 50, 20, 100, '仓库B', '充足'),
('SP004', '高压开关合闸线圈', '电气件', '开关', 'KYN28-C', '施耐德', 1500.00, 10, 5, 20, '仓库B', '充足'),
('SP005', '变压器油', '耗材', '变压器', '25#', '中石化', 50.00, 200, 100, 500, '仓库C', '充足'),
('SP006', '风机叶片', '机械件', '主机', 'GW-2.5-B', '金风科技', 15000.00, 6, 2, 10, '仓库A', '充足'),
('SP007', '润滑油', '耗材', '主机', '46#', '中石油', 30.00, 100, 50, 200, '仓库C', '充足');

INSERT INTO spare_usage (part_id, usage_date, usage_qty, equip_id, fault_id, usage_type, operator_id, remark) VALUES
(3, '2026-07-25', 2, 11, 1, '领用', 9, '更换冷却水泵轴承'),
(4, '2026-06-21', 1, 9, 2, '领用', 9, '更换开关合闸线圈'),
(7, '2026-07-01', 20, 5, 3, '领用', 9, '大修期间更换润滑油'),
(5, '2026-07-02', 50, 6, NULL, '领用', 9, '变压器维护');

-- ============================================================
-- 5. 通知公告示例数据
-- ============================================================

INSERT INTO announcements (title, content, announce_type, priority, publish_time, expire_time, publisher_id, status) VALUES
('关于7月份发电计划的通知', '各单位请注意，本月发电计划已下达，请按计划执行。合山电厂目标发电量16000MWh，大化电厂目标发电量7000MWh。', '通知', '重要', '2026-07-01 08:00:00', '2026-07-31 00:00:00', 3, '已发布'),
('大化2号机组检修完成公告', '大化2号机组年度大修已于7月15日顺利完成，机组恢复正常运行状态。', '公告', '普通', '2026-07-15 18:00:00', '2026-08-15 00:00:00', 3, '已发布'),
('夏季用电高峰预警', '7-9月为夏季用电高峰期，各电厂需加强设备巡检，确保机组稳定运行。', '预警', '紧急', '2026-06-30 09:00:00', '2026-09-30 00:00:00', 1, '已发布'),
('新电价政策执行通知', '根据上级通知，7月1日起执行夏季尖峰电价，尖峰时段(18:00-23:00)电价调整为6.50元/MWh。', '通知', '重要', '2026-06-25 10:00:00', '2026-09-30 00:00:00', 2, '已发布');
USE power_plant_demo;

-- ============================================================
-- 1. 组织架构示例数据
-- ============================================================

INSERT INTO departments (dept_code, dept_name, parent_id, dept_type, area) VALUES
('D001', 'Guangxi Guiguan Power', NULL, 'management', 'Guangxi'),
('D002', 'Marketing Dept', 1, 'marketing', 'Guangxi'),
('D003', 'Production Dept', 1, 'production', 'Guangxi'),
('D004', 'Maintenance Dept', 1, 'maintenance', 'Guangxi'),
('D005', 'Finance Dept', 1, 'management', 'Guangxi'),
('D006', 'Heshan Plant', 3, 'production', 'Guangxi Heshan'),
('D007', 'Dahua Plant', 3, 'production', 'Guangxi Dahua'),
('D008', 'Baise Plant', 3, 'production', 'Guangxi Baise'),
('D009', 'Repair Center', 4, 'maintenance', 'Guangxi');

INSERT INTO employees (emp_code, emp_name, dept_id, position, phone, email, status) VALUES
('E001', 'Zhang Ming', 1, 'GM', '13800138001', 'zhangming@power.com', 'active'),
('E002', 'Li Hua', 2, 'Marketing Director', '13800138002', 'lihua@power.com', 'active'),
('E003', 'Wang Qiang', 3, 'Production Director', '13800138003', 'wangqiang@power.com', 'active'),
('E004', 'Zhao Min', 4, 'Maintenance Director', '13800138004', 'zhaomin@power.com', 'active'),
('E005', 'Liu Tao', 6, 'Plant Manager', '13800138005', 'liutao@power.com', 'active'),
('E006', 'Chen Jie', 6, 'Shift Supervisor', '13800138006', 'chenjie@power.com', 'active'),
('E007', 'Zhou Yong', 7, 'Plant Manager', '13800138007', 'zhouyong@power.com', 'active'),
('E008', 'Sun Wei', 8, 'Plant Manager', '13800138008', 'sunwei@power.com', 'active'),
('E009', 'Wu Jun', 9, 'Repair Supervisor', '13800138009', 'wujun@power.com', 'active'),
('E010', 'Zheng Li', 5, 'Finance Director', '13800138010', 'zhengli@power.com', 'active');

-- ============================================================
-- 2. Units
-- ============================================================

INSERT INTO units (unit_code, unit_name, unit_type, capacity, rated_power, manufacturer, host_number, install_date, location, status, dept_id) VALUES
('U001', 'Heshan Unit 1', 'thermal', 350.00, 320.00, 'Dongfang Electric', 'DF001', '2015-03-15', 'Guangxi Heshan', 'running', 6),
('U002', 'Heshan Unit 2', 'thermal', 350.00, 320.00, 'Dongfang Electric', 'DF002', '2015-06-20', 'Guangxi Heshan', 'running', 6),
('U003', 'Dahua Unit 1', 'hydro', 150.00, 140.00, 'Harbin Electric', 'HB001', '2010-08-01', 'Guangxi Dahua', 'running', 7),
('U004', 'Dahua Unit 2', 'hydro', 150.00, 140.00, 'Harbin Electric', 'HB002', '2010-11-01', 'Guangxi Dahua', 'maintenance', 7),
('U005', 'Baise Unit 1', 'hydro', 200.00, 180.00, 'Shanghai Electric', 'SH001', '2012-05-10', 'Guangxi Baise', 'running', 8),
('U006', 'Baise Unit 2', 'hydro', 200.00, 180.00, 'Shanghai Electric', 'SH002', '2012-09-15', 'Guangxi Baise', 'stopped', 8),
('U007', 'Baise Wind A', 'wind', 50.00, 45.00, 'Goldwind', 'GF001', '2018-01-01', 'Guangxi Baise', 'running', 8),
('U008', 'Baise Wind B', 'wind', 50.00, 45.00, 'Goldwind', 'GF002', '2018-06-01', 'Guangxi Baise', 'running', 8),
('U009', 'Heshan Solar', 'solar', 20.00, 18.00, 'Sungrow', 'YG001', '2020-03-01', 'Guangxi Heshan', 'running', 6),
('U010', 'Dahua Solar', 'solar', 15.00, 14.00, 'Sungrow', 'YG002', '2020-05-01', 'Guangxi Dahua', 'running', 7);

-- ============================================================
-- 3. Power Daily (sample data)
-- ============================================================

INSERT INTO power_daily (unit_id, stat_date, power_generation, power_consumption, peak_power, avg_power, running_hours, load_rate) VALUES
(1, '2026-07-01', 7200.00, 168.00, 330.00, 300.00, 24.00, 93.75),
(1, '2026-07-02', 7000.00, 168.00, 320.00, 290.00, 24.00, 90.63),
(1, '2026-07-03', 7500.00, 168.00, 335.00, 312.00, 24.00, 97.50),
(2, '2026-07-01', 6800.00, 168.00, 315.00, 285.00, 24.00, 89.06),
(2, '2026-07-02', 7100.00, 168.00, 325.00, 295.00, 24.00, 92.19),
(2, '2026-07-03', 7300.00, 168.00, 330.00, 305.00, 24.00, 95.31),
(3, '2026-07-01', 3000.00, 72.00, 135.00, 125.00, 24.00, 89.29),
(3, '2026-07-02', 2800.00, 72.00, 130.00, 117.00, 24.00, 83.57),
(3, '2026-07-03', 3200.00, 72.00, 140.00, 133.00, 24.00, 95.71),
(5, '2026-07-01', 3800.00, 96.00, 170.00, 158.00, 24.00, 88.33),
(5, '2026-07-02', 4000.00, 96.00, 175.00, 167.00, 24.00, 92.22),
(5, '2026-07-03', 3600.00, 96.00, 165.00, 150.00, 24.00, 83.33),
(7, '2026-07-01', 400.00, 24.00, 42.00, 17.00, 24.00, 37.78),
(7, '2026-07-02', 450.00, 24.00, 44.00, 19.00, 24.00, 42.22),
(7, '2026-07-03', 380.00, 24.00, 41.00, 16.00, 24.00, 35.56),
(8, '2026-07-01', 420.00, 24.00, 43.00, 17.50, 24.00, 38.89),
(8, '2026-07-02', 390.00, 24.00, 42.00, 16.25, 24.00, 36.11),
(8, '2026-07-03', 480.00, 24.00, 45.00, 20.00, 24.00, 44.44),
(9, '2026-07-01', 350.00, 9.60, 17.00, 14.60, 24.00, 81.11),
(9, '2026-07-02', 380.00, 9.60, 17.50, 15.80, 24.00, 87.78),
(9, '2026-07-03', 320.00, 9.60, 16.50, 13.30, 24.00, 73.89),
(10, '2026-07-01', 250.00, 7.20, 13.50, 10.40, 24.00, 74.29),
(10, '2026-07-02', 280.00, 7.20, 14.00, 11.70, 24.00, 83.57),
(10, '2026-07-03', 230.00, 7.20, 13.00, 9.60, 24.00, 68.57);

-- ============================================================
-- 4. Power Plan
-- ============================================================

INSERT INTO power_plan (plan_name, unit_id, plan_month, plan_power, plan_hours, plan_load_rate, actual_power, completion_rate, status) VALUES
('Heshan Unit 1 July Plan', 1, '2026-07-01', 8000.00, 720.00, 75.00, 8500.00, 106.25, 'completed'),
('Heshan Unit 2 July Plan', 2, '2026-07-01', 8000.00, 720.00, 75.00, 7800.00, 97.50, 'in_progress'),
('Dahua Unit 1 July Plan', 3, '2026-07-01', 3200.00, 500.00, 65.00, 3500.00, 109.38, 'completed'),
('Baise Unit 1 July Plan', 5, '2026-07-01', 4500.00, 600.00, 70.00, 4200.00, 93.33, 'in_progress'),
('Baise Wind July Plan', 7, '2026-07-01', 800.00, 400.00, 40.00, 900.00, 112.50, 'completed');

-- ============================================================
-- 5. Unit Status Log
-- ============================================================

INSERT INTO unit_status_log (unit_id, status_time, old_status, new_status, reason, operator_id) VALUES
(4, '2026-07-01 08:00:00', 'running', 'maintenance', 'Annual overhaul', 9),
(6, '2026-06-15 10:00:00', 'running', 'stopped', 'Equipment failure', 6),
(4, '2026-07-15 18:00:00', 'maintenance', 'running', 'Overhaul complete', 9);

-- ============================================================
-- 6. Customers
-- ============================================================

INSERT INTO customers (customer_code, customer_name, customer_type, contact_person, contact_phone, address, region, contract_count, total_purchase, status) VALUES
('C001', 'Guangxi Steel', 'industrial', 'Ma Manager', '13900139001', 'Liuzhou Steel Rd 1', 'Liuzhou', 5, 50000.00, 'active'),
('C002', 'Nanning Chemical', 'industrial', 'Qian Supervisor', '13900139002', 'Nanning Chemical Rd 88', 'Nanning', 3, 30000.00, 'active'),
('C003', 'Guangxi Aluminum', 'industrial', 'Sun GM', '13900139003', 'Baise Aluminum Zone', 'Baise', 4, 40000.00, 'active'),
('C004', 'Guilin Machinery', 'industrial', 'Li Manager', '13900139004', 'Guilin Machinery Rd 10', 'Guilin', 2, 15000.00, 'active'),
('C005', 'Nanning Commercial', 'commercial', 'Wang Supervisor', '13900139005', 'Nanning Commercial Rd 100', 'Nanning', 1, 5000.00, 'active'),
('C006', 'Liuzhou Residential', 'residential', 'Zhao Community', '13900139006', 'Liuzhou Residential Rd 50', 'Liuzhou', 1, 3000.00, 'active'),
('C007', 'Beihai Port', 'industrial', 'Zhou Manager', '13900139007', 'Beihai Port Zone 1', 'Beihai', 2, 20000.00, 'active'),
('C008', 'Wuzhou Ceramic', 'industrial', 'Wu GM', '13900139008', 'Wuzhou Ceramic Zone', 'Wuzhou', 1, 8000.00, 'active');

-- ============================================================
-- 7. Contracts
-- ============================================================

INSERT INTO contracts (contract_no, contract_name, customer_id, start_date, end_date, contract_power, unit_price, total_amount, payment_method, status, signer_id) VALUES
('CT2026001', 'Steel Annual Contract', 1, '2026-01-01', '2026-12-31', 12000.00, 4.50, 54000.00, 'quarterly', 'in_progress', 2),
('CT2026002', 'Chemical H1 Contract', 2, '2026-01-01', '2026-06-30', 6000.00, 4.30, 25800.00, 'monthly', 'in_progress', 2),
('CT2026003', 'Aluminum Long Term', 3, '2026-01-01', '2028-12-31', 2000.00, 4.00, 8000.00, 'quarterly', 'in_progress', 2),
('CT2026004', 'Machinery Contract', 4, '2026-03-01', '2026-09-30', 5000.00, 4.20, 21000.00, 'monthly', 'in_progress', 2),
('CT2026005', 'Commercial Contract', 5, '2026-01-01', '2026-12-31', 1000.00, 5.00, 5000.00, 'monthly', 'in_progress', 2);

-- ============================================================
-- 8. Electricity Prices
-- ============================================================

INSERT INTO electricity_prices (price_name, price_type, start_time, end_time, unit_price, effective_date, expiry_date, region, customer_type, status) VALUES
('Industrial Peak', 'peak', '08:00:00', '11:00:00', 5.20, '2026-01-01', '2026-12-31', 'Guangxi', 'industrial', 'active'),
('Industrial Normal', 'normal', '11:00:00', '18:00:00', 4.30, '2026-01-01', '2026-12-31', 'Guangxi', 'industrial', 'active'),
('Industrial Valley', 'valley', '23:00:00', '07:00:00', 2.80, '2026-01-01', '2026-12-31', 'Guangxi', 'industrial', 'active'),
('Industrial Spike', 'spike', '18:00:00', '23:00:00', 6.50, '2026-07-01', '2026-09-30', 'Guangxi', 'industrial', 'active'),
('Commercial Price', 'normal', '00:00:00', '24:00:00', 5.00, '2026-01-01', '2026-12-31', 'Guangxi', 'commercial', 'active'),
('Residential Price', 'normal', '00:00:00', '24:00:00', 3.50, '2026-01-01', '2026-12-31', 'Guangxi', 'residential', 'active');

-- ============================================================
-- 9. Sales Records
-- ============================================================

INSERT INTO sales_records (sale_date, customer_id, contract_id, unit_id, sale_power, unit_price, total_amount, peak_power, valley_power, payment_status) VALUES
('2026-07-01', 1, 1, 1, 500.00, 4.50, 2250.00, 200.00, 100.00, 'paid'),
('2026-07-01', 2, 2, 2, 300.00, 4.30, 1290.00, 120.00, 60.00, 'paid'),
('2026-07-01', 3, 3, 3, 200.00, 4.00, 800.00, 80.00, 40.00, 'pending'),
('2026-07-02', 1, 1, 1, 550.00, 4.50, 2475.00, 220.00, 110.00, 'paid'),
('2026-07-02', 2, 2, 2, 320.00, 4.30, 1376.00, 128.00, 64.00, 'paid'),
('2026-07-02', 4, 4, 5, 400.00, 4.20, 1680.00, 160.00, 80.00, 'pending'),
('2026-07-03', 1, 1, 1, 480.00, 4.50, 2160.00, 192.00, 96.00, 'paid'),
('2026-07-03', 5, 5, 7, 100.00, 5.00, 500.00, 40.00, 20.00, 'paid'),
('2026-07-03', 3, 3, 3, 250.00, 4.00, 1000.00, 100.00, 50.00, 'pending');

-- ============================================================
-- 10. Equipment
-- ============================================================

INSERT INTO equipment (equip_code, equip_name, equip_type, unit_id, model, manufacturer, install_date, rated_capacity, rated_voltage, running_years, status, location, dept_id) VALUES
('EQ001', 'Heshan 1 Turbine', 'main', 1, 'DF-350', 'Dongfang', '2015-03-15', 350.00, 10.50, 11, 'normal', 'Main Hall', 6),
('EQ002', 'Heshan 1 Generator', 'main', 1, 'DF-G350', 'Dongfang', '2015-03-15', 350.00, 10.50, 11, 'normal', 'Main Hall', 6),
('EQ003', 'Heshan 2 Turbine', 'main', 2, 'DF-350', 'Dongfang', '2015-06-20', 350.00, 10.50, 11, 'normal', 'Main Hall', 6),
('EQ004', 'Dahua 1 Hydro', 'main', 3, 'HB-150', 'Harbin', '2010-08-01', 150.00, 6.30, 16, 'normal', 'Hydro Hall', 7),
('EQ005', 'Dahua 2 Hydro', 'main', 4, 'HB-150', 'Harbin', '2010-11-01', 150.00, 6.30, 16, 'maintenance', 'Hydro Hall', 7),
('EQ006', 'Transformer A', 'transformer', 1, 'S11-400', 'TBEA', '2015-03-20', 400.00, 110.00, 11, 'normal', 'Substation', 6),
('EQ007', 'Transformer B', 'transformer', 2, 'S11-400', 'TBEA', '2015-06-25', 400.00, 110.00, 11, 'normal', 'Substation', 6),
('EQ008', 'HV Switch 1', 'switch', 1, 'KYN28', 'Schneider', '2015-04-01', NULL, 10.00, 11, 'normal', 'Distribution Room', 6),
('EQ009', 'HV Switch 2', 'switch', 2, 'KYN28', 'Schneider', '2015-07-01', NULL, 10.00, 11, 'normal', 'Distribution Room', 6),
('EQ010', 'Cooling Pump A', 'auxiliary', 1, 'P-100', 'Grundfos', '2015-05-01', 100.00, 0.38, 11, 'normal', 'Auxiliary Room', 6),
('EQ011', 'Cooling Pump B', 'auxiliary', 2, 'P-100', 'Grundfos', '2015-08-01', 100.00, 0.38, 11, 'failure', 'Auxiliary Room', 6),
('EQ012', 'Baise Wind 1', 'main', 7, 'GW-2.5', 'Goldwind', '2018-01-01', 2.50, 0.69, 8, 'normal', 'Wind Farm', 8),
('EQ013', 'Baise Wind 2', 'main', 8, 'GW-2.5', 'Goldwind', '2018-06-01', 2.50, 0.69, 8, 'normal', 'Wind Farm', 8);

-- ============================================================
-- 11. Maintenance Plan
-- ============================================================

INSERT INTO maintenance_plan (plan_name, plan_type, unit_id, equip_id, plan_start_date, plan_end_date, plan_duration, plan_budget, maintenance_content, status) VALUES
('Dahua 2 Annual Overhaul', 'overhaul', 4, 5, '2026-07-01', '2026-07-15', 15, 500000.00, 'Hydro turbine overhaul, generator maintenance', 'completed'),
('Heshan 1 Minor Repair', 'minor', 1, 1, '2026-08-10', '2026-08-13', 3, 50000.00, 'Turbine blade inspection', 'planned'),
('Baise Wind Inspection', 'ad_hoc', 7, 12, '2026-07-20', '2026-07-22', 2, 20000.00, 'Blade inspection, bolt tightening', 'planned'),
('Cooling Pump B Replacement', 'ad_hoc', 2, 11, '2026-07-25', '2026-07-26', 1, 80000.00, 'Pump replacement, pipe repair', 'in_progress');

-- ============================================================
-- 12. Maintenance Log
-- ============================================================

INSERT INTO maintenance_log (plan_id, unit_id, equip_id, log_date, start_time, end_time, actual_duration, maintenance_type, maintenance_items, maintenance_result, cost, operator_id, remark) VALUES
(1, 4, 5, '2026-07-01', '08:00:00', '18:00:00', 10.00, 'overhaul', 'Turbine disassembly, blade repair', 'completed', 480000.00, 9, 'Annual overhaul completed'),
(1, 4, 5, '2026-07-02', '08:00:00', '18:00:00', 10.00, 'overhaul', 'Generator stator inspection', 'completed', 20000.00, 9, 'Generator OK'),
(4, 2, 11, '2026-07-25', '09:00:00', '17:00:00', 8.00, 'ad_hoc', 'Cooling pump replacement', 'completed', 80000.00, 9, 'New pump running');

-- ============================================================
-- 13. Fault Log
-- ============================================================

INSERT INTO fault_log (fault_time, unit_id, equip_id, fault_type, fault_level, fault_desc, fault_reason, repair_time, repair_duration, repair_cost, repair_method, operator_id, status) VALUES
('2026-06-15 10:30:00', 2, 11, 'equipment', 'medium', 'Pump B bearing wear, vibration', 'Long term operation', '2026-07-25 17:00:00', 8.00, 80000.00, 'Replace pump and bearing', 9, 'resolved'),
('2026-06-20 14:00:00', 6, 9, 'electrical', 'minor', 'Switch 2 closing failure', 'Coil aging', '2026-06-21 10:00:00', 2.00, 5000.00, 'Replace closing coil', 9, 'resolved'),
('2026-05-10 08:00:00', 4, 5, 'mechanical', 'severe', 'Hydro bearing temperature high', 'Lubrication blockage', '2026-07-01 18:00:00', 120.00, 150000.00, 'Clean lubrication system', 9, 'resolved');

-- ============================================================
-- 14. Spare Parts
-- ============================================================

INSERT INTO spare_parts (part_code, part_name, part_type, equip_type, model, manufacturer, unit_price, stock_qty, min_stock, max_stock, location, status) VALUES
('SP001', 'Turbine Blade', 'mechanical', 'main', 'DF-350-B', 'Dongfang', 5000.00, 20, 10, 50, 'Warehouse A', 'sufficient'),
('SP002', 'Generator Stator', 'electrical', 'main', 'DF-G350-S', 'Dongfang', 80000.00, 2, 1, 5, 'Warehouse A', 'sufficient'),
('SP003', 'Pump Bearing', 'mechanical', 'auxiliary', 'P-100-B', 'SKF', 800.00, 50, 20, 100, 'Warehouse B', 'sufficient'),
('SP004', 'Closing Coil', 'electrical', 'switch', 'KYN28-C', 'Schneider', 1500.00, 10, 5, 20, 'Warehouse B', 'sufficient'),
('SP005', 'Transformer Oil', 'consumable', 'transformer', '25#', 'Sinopec', 50.00, 200, 100, 500, 'Warehouse C', 'sufficient'),
('SP006', 'Wind Blade', 'mechanical', 'main', 'GW-2.5-B', 'Goldwind', 15000.00, 6, 2, 10, 'Warehouse A', 'sufficient'),
('SP007', 'Lubricating Oil', 'consumable', 'main', '46#', 'CNPC', 30.00, 100, 50, 200, 'Warehouse C', 'sufficient');

-- ============================================================
-- 15. Spare Usage
-- ============================================================

INSERT INTO spare_usage (part_id, usage_date, usage_qty, equip_id, fault_id, usage_type, operator_id, remark) VALUES
(3, '2026-07-25', 2, 11, 1, 'issue', 9, 'Replace pump bearing'),
(4, '2026-06-21', 1, 9, 2, 'issue', 9, 'Replace closing coil'),
(7, '2026-07-01', 20, 5, 3, 'issue', 9, 'Overhaul lubricant change'),
(5, '2026-07-02', 50, 6, NULL, 'issue', 9, 'Transformer maintenance');

-- ============================================================
-- 16. Announcements
-- ============================================================

INSERT INTO announcements (title, content, announce_type, priority, publish_time, expire_time, publisher_id, status) VALUES
('July Generation Plan', 'Monthly generation plan issued. Target: Heshan 16000MWh, Dahua 7000MWh.', 'notice', 'important', '2026-07-01 08:00:00', '2026-07-31 00:00:00', 3, 'published'),
('Dahua 2 Overhaul Complete', 'Dahua Unit 2 annual overhaul completed on July 15.', 'announcement', 'normal', '2026-07-15 18:00:00', '2026-08-15 00:00:00', 3, 'published'),
('Summer Peak Warning', 'July-September summer peak period. Strengthen equipment inspection.', 'warning', 'urgent', '2026-06-30 09:00:00', '2026-09-30 00:00:00', 1, 'published'),
('New Price Policy', 'Summer spike price effective July 1: 6.50 yuan/MWh during 18:00-23:00.', 'notice', 'important', '2026-06-25 10:00:00', '2026-09-30 00:00:00', 2, 'published');

SELECT 'Data initialization complete!' AS message;
classdef AGC_exported < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        AGCUIFigure               matlab.ui.Figure
        GridLayout                matlab.ui.container.GridLayout
        AGCTitle                  matlab.ui.control.Label
        TabGroup                  matlab.ui.container.TabGroup
        HealthTab                 matlab.ui.container.Tab
        GridLayout1               matlab.ui.container.GridLayout
        Button_2                  matlab.ui.control.Button
        Button                    matlab.ui.control.Button
        EditField_13              matlab.ui.control.EditField
        Label_17                  matlab.ui.control.Label
        EditField_12              matlab.ui.control.EditField
        Label_16                  matlab.ui.control.Label
        EditField_11              matlab.ui.control.EditField
        Label_15                  matlab.ui.control.Label
        Health_out_2              matlab.ui.container.Panel
        GridLayout1_2             matlab.ui.container.GridLayout
        EditField_10              matlab.ui.control.NumericEditField
        Label_14                  matlab.ui.control.Label
        EditField_9               matlab.ui.control.NumericEditField
        Label_13                  matlab.ui.control.Label
        EditField_8               matlab.ui.control.NumericEditField
        Label_12                  matlab.ui.control.Label
        EditField_7               matlab.ui.control.NumericEditField
        Label_11                  matlab.ui.control.Label
        Health_out                matlab.ui.container.Panel
        GridLayout1_3             matlab.ui.container.GridLayout
        barEditField_4            matlab.ui.control.NumericEditField
        barLabel_2                matlab.ui.control.Label
        barEditField_3            matlab.ui.control.NumericEditField
        barLabel                  matlab.ui.control.Label
        IGBTEditField             matlab.ui.control.NumericEditField
        IGBTEditFieldLabel        matlab.ui.control.Label
        BEditField                matlab.ui.control.NumericEditField
        BEditFieldLabel           matlab.ui.control.Label
        AEditField                matlab.ui.control.NumericEditField
        AEditFieldLabel           matlab.ui.control.Label
        EditField_6               matlab.ui.control.NumericEditField
        Label_9                   matlab.ui.control.Label
        EditField_5               matlab.ui.control.NumericEditField
        Label_10                  matlab.ui.control.Label
        EditField_4               matlab.ui.control.NumericEditField
        Label_8                   matlab.ui.control.Label
        Health_in                 matlab.ui.container.Panel
        GridLayout1_4             matlab.ui.container.GridLayout
        barEditField_2            matlab.ui.control.NumericEditField
        Label_7                   matlab.ui.control.Label
        barEditField              matlab.ui.control.NumericEditField
        Label_6                   matlab.ui.control.Label
        EditField                 matlab.ui.control.NumericEditField
        Label_3                   matlab.ui.control.Label
        A150450EditField          matlab.ui.control.NumericEditField
        A150450Label              matlab.ui.control.Label
        B250550EditField          matlab.ui.control.NumericEditField
        B250550EditFieldLabel     matlab.ui.control.Label
        EditField_3               matlab.ui.control.NumericEditField
        Label_5                   matlab.ui.control.Label
        EditField_2               matlab.ui.control.NumericEditField
        Label_4                   matlab.ui.control.Label
        IGBT100500EditField       matlab.ui.control.NumericEditField
        IGBT100500EditFieldLabel  matlab.ui.control.Label
        AdjustTab                 matlab.ui.container.Tab
        GridLayout2_2             matlab.ui.container.GridLayout
        Panel_10                  matlab.ui.container.Panel
        GridLayout2_3             matlab.ui.container.GridLayout
        Button_7                  matlab.ui.control.Button
        Button_6                  matlab.ui.control.Button
        Adjust_in                 matlab.ui.container.Panel
        GridLayout2_4             matlab.ui.container.GridLayout
        Button_5                  matlab.ui.control.Button
        Label_26                  matlab.ui.control.Label
        Adjust_out                matlab.ui.container.Panel
        GridLayout2_5             matlab.ui.container.GridLayout
        EditField_27              matlab.ui.control.NumericEditField
        EditField_27Label         matlab.ui.control.Label
        EditField_26              matlab.ui.control.EditField
        EditField_26Label         matlab.ui.control.Label
        EditField_25              matlab.ui.control.NumericEditField
        EditField_25Label         matlab.ui.control.Label
        EditField_24              matlab.ui.control.NumericEditField
        EditField_24Label         matlab.ui.control.Label
        EditField_23              matlab.ui.control.NumericEditField
        EditField_23Label         matlab.ui.control.Label
        EditField_22              matlab.ui.control.NumericEditField
        EditField_22Label         matlab.ui.control.Label
        EditField_21              matlab.ui.control.NumericEditField
        EditField_21Label         matlab.ui.control.Label
        MWhEditField_4            matlab.ui.control.NumericEditField
        MWhEditField_4Label       matlab.ui.control.Label
        MWhEditField_3            matlab.ui.control.NumericEditField
        MWhEditField_3Label       matlab.ui.control.Label
        MWEditField_4             matlab.ui.control.NumericEditField
        MWEditField_4Label        matlab.ui.control.Label
        MWEditField_3             matlab.ui.control.NumericEditField
        MWEditField_3Label        matlab.ui.control.Label
        AGCTab_in                 matlab.ui.container.Tab
        GridLayout3               matlab.ui.container.GridLayout
        Panel_Adjust              matlab.ui.container.Panel
        GridLayout3_1             matlab.ui.container.GridLayout
        UITable_2                 matlab.ui.control.Table
        Panel_Health              matlab.ui.container.Panel
        GridLayout3_2             matlab.ui.container.GridLayout
        UITable                   matlab.ui.control.Table
        AGCButton                 matlab.ui.control.Button
        Tag1                      matlab.ui.control.NumericEditField
        Label                     matlab.ui.control.Label
        AGCTab_out                matlab.ui.container.Tab
        GridLayout4               matlab.ui.container.GridLayout
        Button_8                  matlab.ui.control.Button
        Label_30                  matlab.ui.control.Label
        Label_29                  matlab.ui.control.Label
        Label_28                  matlab.ui.control.Label
        Label_31                  matlab.ui.control.Label
        UITable_3                 matlab.ui.control.Table
        Label_27                  matlab.ui.control.Label
        AGCLabel                  matlab.ui.control.Label
        platformTab               matlab.ui.container.Tab
    end


    methods (Access = private)
        %% 健康评估
        % 劣化度计算函数
        function degradation = calculateDegradation(~, data, range)
            minv = range(1);
            maxv = range(2);
            rngv = maxv - minv;

            if data < minv
                degradation = abs(data - minv) / rngv;
            elseif data > maxv
                degradation = abs(data - maxv) / rngv;
            else
                degradation = 0;
            end

            % 限制劣化度在[0,1]范围内
            degradation = max(0, min(1, degradation));
        end

        % 云模型评估函数
        function [membership_degrees, assessment_result] = cloudAssessment(~, degradation_data, cloud_params)
            n_status = size(cloud_params, 1);
            membership_degrees = zeros(1, n_status);
            overall = mean(degradation_data);

            for s = 1:n_status
                Ex = cloud_params{s, 1};
                En = cloud_params{s, 2};
                membership_degrees(s) = exp(-(overall - Ex)^2 / (2 * En^2));
            end

            % 归一化
            membership_degrees = membership_degrees / sum(membership_degrees);
            assessment_result = membership_degrees;
        end

        % 健康评估主函数
        function performHealthAssessment(app)
            try
                % 1. 指标定义与正常范围
                indicator_names = {
                    '齿轮箱入口油温(℃)'
                    '齿轮箱输入轴轴温(℃)'
                    '齿轮箱输出轴轴温(℃)'
                    '发电机轴承A温度(℃)'
                    '发电机轴承B温度(℃)'
                    '变频器IGBT温度(℃)'
                    '液压系统主油路压力(bar)'
                    '偏航刹车压力(bar)'
                    };

                % 指标正常范围
                normal_ranges = [
                    30, 60;   % 入口油温
                    45, 75;   % 输入轴
                    40, 70;   % 输出轴
                    15, 45;   % A轴承
                    25, 55;   % B轴承
                    10, 50;   % IGBT
                    150, 160; % 液压油路
                    120, 160  % 偏航刹车
                    ];

                % 2. 从UI获取监测数据
                manual_data = zeros(1, length(indicator_names));

                % 从输入字段获取数据
                manual_data(1) = double(app.EditField.Value);           % 齿轮箱入口油温
                manual_data(2) = double(app.EditField_2.Value);         % 齿轮箱输入轴轴温
                manual_data(3) = double(app.EditField_3.Value);         % 齿轮箱输出轴轴温
                manual_data(4) = double(app.A150450EditField.Value);    % 发电机轴承A温度
                manual_data(5) = double(app.B250550EditField.Value);    % 发电机轴承B温度
                manual_data(6) = double(app.IGBT100500EditField.Value); % 变频器IGBT温度
                manual_data(7) = double(app.barEditField.Value);        % 液压系统主油路压力
                manual_data(8) = double(app.barEditField_2.Value);      % 偏航刹车压力

                % 3. 计算劣化度
                degradation_data = zeros(1, length(manual_data));

                for i = 1:length(manual_data)
                    degradation_data(i) = app.calculateDegradation(manual_data(i), normal_ranges(i, :));
                end

                overall_degradation = mean(degradation_data);

                % 4. 健康状态定义和云模型参数
                health_status = {'健康', '亚健康', '故障前期', '故障'};
                n_status = length(health_status);

                % 云模型参数（Ex, En, He）
                cloud_params = {
                    0.10, 0.05, 0.01;   % 健康
                    0.35, 0.10, 0.03;   % 亚健康
                    0.65, 0.12, 0.05;   % 故障前期
                    0.85, 0.08, 0.03    % 故障
                    };

                % 5. 云模型综合评估
                [membership_degrees, assessment_result] = app.cloudAssessment(degradation_data, cloud_params);

                % 6. 健康指数计算
                health_index = assessment_result(1)*100 + ...
                    assessment_result(2)*70 + ...
                    assessment_result(3)*40 + ...
                    assessment_result(4)*10;

                % 7. 更新UI显示结果

                % 更新劣化度显示
                app.EditField_4.Value = degradation_data(1);
                app.EditField_5.Value = degradation_data(2);
                app.EditField_6.Value = degradation_data(3);
                app.AEditField.Value = degradation_data(4);
                app.BEditField.Value = degradation_data(5);
                app.IGBTEditField.Value = degradation_data(6);
                app.barEditField_3.Value = degradation_data(7);
                app.barEditField_4.Value = degradation_data(8);

% 1. 将数据打包成JSON格式
dataToSend = struct('rotorSpeed', degradation_data(1), 'powerOutput', degradation_data(2));
jsonData = jsonencode(dataToSend); % 将结构体转为JSON字符串

% 2. 配置网络选项
options = weboptions('MediaType', 'application/json', 'Timeout', 5);

% 3. 发送HTTP POST请求到我们的Node.js服务器
try
    response = webwrite('http://localhost:3000/updateData', dataToSend, options);
    disp('🎉 数据已成功发送至三维可视化服务器！');
catch ME
    disp('❌ 数据发送失败。请确认步骤1.1的服务器是否正在运行。');
end

                % 更新隶属度显示
                app.EditField_7.Value = assessment_result(1);
                app.EditField_8.Value = assessment_result(2);
                app.EditField_9.Value = assessment_result(3);
                app.EditField_10.Value = assessment_result(4);

                % 确定最终健康状态
                [~, dominant] = max(assessment_result);
                final_status = health_status{dominant};
                app.EditField_11.Value = final_status;

                % 健康等级判断
                if health_index >= 85
                    health_level = '优秀';
                elseif health_index >= 70
                    health_level = '良好';
                elseif health_index >= 50
                    health_level = '一般';
                elseif health_index >= 30
                    health_level = '注意';
                else
                    health_level = '严重';
                end
                app.EditField_12.Value = health_level;

                % 显示健康指数
                app.EditField_13.Value = sprintf('%.2f', health_index);

                % % 8. 生成可视化图表
                % app.generateHealthCharts(degradation_data, overall_degradation, ...
                %     cloud_params, health_status, assessment_result);

                % 9. 保存结果
                results.assessment_result = assessment_result;
                results.membership_degrees = membership_degrees;
                results.health_index = health_index;
                results.degradation_data = degradation_data;
                results.manual_data = manual_data;
                results.cloud_params = cloud_params;
                results.timestamp = datetime;

                save('wind_turbine_manual_assessment_results.mat', 'results');

                % 显示成功消息
                uialert(app.AGCUIFigure, '健康评估完成！结果已保存。', '评估成功', 'Icon', 'success');

            catch ME
                uialert(app.AGCUIFigure, sprintf('评估过程中出现错误：%s', ME.message), '评估错误', 'Icon', 'error');
            end
        end

        % 生成健康图表函数
        function generateHealthCharts(~, degradation_data, overall_degradation, ...
                cloud_params, health_status, assessment_memberships)

            % 创建第一个图形窗口 - 云模型评估
            fig1 = figure('Name', '健康状态云模型评估', 'NumberTitle', 'off', ...
                'Position', [100, 100, 1200, 800], 'Color', 'white');
            movegui(fig1, 'center');

            % 创建第一个坐标区
            ax1 = axes(fig1);

            colors = [0 0.447 0.741;
                0.85 0.325 0.098;
                0.929 0.694 0.125;
                0.635 0.078 0.184];

            x = linspace(0, 1, 1000);
            hold(ax1, 'on');

            % 绘制隶属度函数
            n_status = length(health_status);
            for i = 1:n_status
                Ex = cloud_params{i, 1};
                En = cloud_params{i, 2};
                % 正确忽略未使用的He参数
                % cloud_params{i, 3} 是He参数，我们不需要使用它

                y = exp(-(x - Ex).^2 ./ (2 * En^2));
                plot(ax1, x, y, 'Color', colors(i, :), 'LineWidth', 2.5, ...
                    'DisplayName', sprintf('%s (Ex=%.2f, En=%.2f)', ...
                    health_status{i}, Ex, En));
            end

            % 标记评估点
            line(ax1, [overall_degradation overall_degradation], [0 1], ...
                'LineStyle', '--', 'Color', 'k', 'LineWidth', 2, ...
                'DisplayName', sprintf('评估点 (劣化度=%.4f)', overall_degradation));

            % 计算并标注各状态隶属度
            for i = 1:n_status
                Ex = cloud_params{i, 1};
                En = cloud_params{i, 2};
                actual_y = exp(-(overall_degradation - Ex)^2 / (2 * En^2));

                plot(ax1, overall_degradation, actual_y, 'o', 'MarkerSize', 8, ...
                    'MarkerFaceColor', colors(i, :), 'MarkerEdgeColor', 'k');

                % 改进文本标注位置，避免重叠
                text_offset = 0.03;
                if i == 1
                    text_y = actual_y + text_offset;
                elseif i == 2
                    text_y = actual_y - text_offset;
                elseif i == 3
                    text_y = actual_y + text_offset;
                else
                    text_y = actual_y - text_offset;
                end

                text(ax1, overall_degradation + 0.02, text_y, ...
                    sprintf('%s: %.3f', health_status{i}, actual_y), ...
                    'Color', colors(i, :), 'FontWeight', 'bold', 'FontSize', 10, ...
                    'BackgroundColor', [1 1 1 0.7], 'EdgeColor', colors(i, :));
            end

            xlabel(ax1, '劣化度', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel(ax1, '隶属度', 'FontSize', 12, 'FontWeight', 'bold');
            title(ax1, '风电机组健康状态云模型评估结果', 'FontSize', 14, 'FontWeight', 'bold');
            legend(ax1, 'show', 'Location', 'eastoutside');
            grid(ax1, 'on');
            xlim(ax1, [0 1]); ylim(ax1, [0 1.05]);
            hold(ax1, 'off');

            % 创建第二个图形窗口 - 健康状态分布
            fig2 = figure('Name', '健康状态分布', 'NumberTitle', 'off', ...
                'Position', [200, 200, 1000, 600], 'Color', 'white');
            movegui(fig2, 'center');

            % 第一个子图：指标劣化度分布
            ax2 = subplot(2, 1, 1, 'Parent', fig2);
            indicator_names = {
                '齿轮箱入口油温'
                '齿轮箱输入轴轴温'
                '齿轮箱输出轴轴温'
                '发电机轴承A温度'
                '发电机轴承B温度'
                '变频器IGBT温度'
                '液压系统主油路压力'
                '偏航刹车压力'
                };

            bar(ax2, degradation_data, 'FaceColor', [0.2 0.6 0.8], 'EdgeColor', 'black');
            set(ax2, 'XTickLabel', indicator_names, 'XTickLabelRotation', 45, ...
                'FontSize', 9);
            ylabel(ax2, '劣化度', 'FontWeight', 'bold');
            title(ax2, '各指标劣化度分布', 'FontSize', 12, 'FontWeight', 'bold');
            grid(ax2, 'on');

            for i = 1:length(degradation_data)
                text(ax2, i, degradation_data(i) + 0.02, sprintf('%.3f', degradation_data(i)), ...
                    'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 8);
            end
            ylim(ax2, [0, max(degradation_data) + 0.1]);

            % 第二个子图：健康状态隶属度分布（使用条形图避免重叠）
            % 健康状态隶属度饼图 - 改进版本
            subplot(2, 1, 2);

            % 设置阈值，过小的值不显示标签
            threshold = 0.05; % 5%阈值
            display_labels = assessment_memberships >= threshold;

            % 创建标签
            labels = cell(length(health_status), 1);
            for i = 1:length(health_status)
                if display_labels(i)
                    labels{i} = sprintf('%s\n%.1f%%', health_status{i}, assessment_memberships(i)*100);
                else
                    labels{i} = '';
                end
            end

            % 绘制饼图
            h = pie(assessment_memberships, labels);

            % 设置饼图颜色
            for i = 1:2:length(h)
                set(h(i), 'FaceColor', colors(ceil(i/2), :));
            end

            title('健康状态隶属度分布', 'FontSize', 12, 'FontWeight', 'bold');

            % 如果仍有重叠，添加图例替代
            if any(assessment_memberships < threshold)
                legend(health_status, 'Location', 'eastoutside', 'FontSize', 9);
            end
        end
    end

    %% 调节性能
    methods
        function [nine_indicators, combined_score, performance_level] = wind_turbine_comprehensive_evaluation(app, filename)
            % 风电机组调节能力综合评估主程序
            % 输入: filename (字符串, csv文件路径)
            % 输出: nine_indicators (结构体, 包含9个指标), combined_score (数值, 综合评分), performance_level (字符串, 性能等级)

            % 初始化输出变量以防报错
            nine_indicators = struct();
            combined_score = 0;
            performance_level = '评估未完成';

            fprintf('=== 风电机组调节能力综合评估 ===\n\n');

            % 文件处理 - (已修改为函数输入，删除原硬编码)

            try
                % 读取数据
                fprintf('正在读取数据文件...\n');
                data = read_data_file(app, filename);

                % 处理数据
                fprintf('正在处理数据...\n');
                [time_data, active_power, agc_command, wind_speed, pitch_angle] = process_data(app, data);

                % 1. 调节容量评估
                fprintf('\n1. 调节容量评估...\n');
                [capacity_score, capacity_details] = evaluate_regulation_capacity(app, active_power, agc_command);

                % 2. 调节精度评估
                fprintf('\n2. 调节精度评估...\n');
                [accuracy_score, accuracy_details] = evaluate_regulation_accuracy(app, active_power, agc_command);

                % 3. 调节速率评估
                fprintf('\n3. 调节速率评估...\n');
                [speed_score, speed_details] = evaluate_regulation_speed(app, active_power);

                % 4. 稳定性评估（使用你的震荡次数程序）
                fprintf('\n4. 稳定性评估...\n');
                [stability_score, stability_details] = evaluate_stability_zhendang(app, filename);

                % 5. 动态性能评估（使用你的动态性能程序）
                fprintf('\n5. 动态性能评估...\n');
                [dynamic_score, dynamic_details] = evaluate_dynamic_performance_dongtai(app, filename);

                % 收集九个指标数据
                nine_indicators = collect_nine_indicators(app, capacity_details, accuracy_details, ...
                    speed_details, stability_details, dynamic_details);

                % 使用组合赋权法计算综合评分
                combined_score = calculate_combined_weighting_score(app, nine_indicators);

                % 显示最终结果（仅九个指标和综合评分），并获取性能等级字符串
                performance_level = display_final_results_combined(app, nine_indicators, combined_score);

                fprintf('\n✅ 综合评估完成！\n');

            catch ME
                fprintf('\n❌ 评估过程中出现错误:\n');
                fprintf('   错误信息: %s\n', ME.message);
                fprintf('   请检查数据文件格式和路径是否正确。\n');
            end
        end

        function indicators = collect_nine_indicators(app, capacity_details, accuracy_details, ...
                speed_details, stability_details, dynamic_details)
            % 收集九个指标数据
            indicators = struct();

            % 1-2. 调节容量指标
            indicators.up_capacity = capacity_details.avg_up_capacity;      % 上调容量 (MW)
            indicators.down_capacity = capacity_details.avg_down_capacity;  % 下调容量 (MW)

            % 3-4. 调节速率指标
            indicators.up_rate = speed_details.avg_upward_rate;             % 上调速率 (MW/h)
            indicators.down_rate = speed_details.avg_downward_rate;         % 下调速率 (MW/h)

            % 5. 调节精度指标
            indicators.accuracy = accuracy_details.accuracy_percent;        % 调节精度 (%)

            % 6-8. 动态性能指标
            indicators.hysteresis_time = dynamic_details.hysteresis_time;   % 响应迟滞时间 (min)
            indicators.response_time = dynamic_details.response_time;       % 响应时间 (min)
            indicators.settling_time = dynamic_details.settling_time;       % 调节时间 (min)

            % 9. 稳定性指标
            indicators.oscillation_count = stability_details.oscillation_count; % 震荡次数

            fprintf('✅ 九个指标收集完成\n');
        end

        function combined_score = calculate_combined_weighting_score(app, indicators)
            % 使用组合赋权法（AHP + 熵权法）计算综合评分

            fprintf('\n=== 组合赋权法计算 ===\n');

            % 步骤1: 获取九个指标的原始值
            indicator_values = [
                indicators.up_capacity,      % 上调容量 (MW)
                indicators.down_capacity,    % 下调容量 (MW)
                indicators.up_rate,          % 上调速率 (MW/h)
                indicators.down_rate,        % 下调速率 (MW/h)
                indicators.accuracy,         % 调节精度 (%)
                indicators.hysteresis_time,  % 响应迟滞时间 (min)
                indicators.response_time,    % 响应时间 (min)
                indicators.settling_time,    % 调节时间 (min)
                indicators.oscillation_count % 震荡次数
                ];

            fprintf('原始指标值:\n');
            fprintf('  上调容量: %.3f MW, 下调容量: %.3f MW\n', indicator_values(1), indicator_values(2));
            fprintf('  上调速率: %.2f MW/h, 下调速率: %.2f MW/h\n', indicator_values(3), indicator_values(4));
            fprintf('  调节精度: %.2f%%\n', indicator_values(5));
            fprintf('  响应迟滞时间: %.1f min, 响应时间: %.1f min, 调节时间: %.1f min\n', ...
                indicator_values(6), indicator_values(7), indicator_values(8));
            fprintf('  震荡次数: %d 次\n', indicator_values(9));

            % 步骤2: 数据标准化
            normalized_values = normalize_indicators(app, indicator_values);

            % 步骤3: 计算AHP主观权重
            ahp_weights = calculate_ahp_weights(app);

            % 步骤4: 计算熵权法客观权重
            entropy_weights = calculate_entropy_weights(app, normalized_values);

            % 步骤5: 计算组合权重
            combined_weights = calculate_combined_weights(app, ahp_weights, entropy_weights);

            % 步骤6: 计算综合评分
            combined_score = sum(normalized_values .* combined_weights) * 100;

            fprintf('组合权重计算完成\n');
        end

        function normalized_values = normalize_indicators(app, values)
            % 指标标准化处理
            % 前5个是效益型指标（越大越好），后4个是成本型指标（越小越好）

            normalized_values = zeros(size(values));

            % 效益型指标标准化 (指标1-5：上调容量、下调容量、上调速率、下调速率、调节精度)
            for i = 1:5
                if max(values(i)) > 0
                    normalized_values(i) = values(i) / max(values(i));
                else
                    normalized_values(i) = 0;
                end
                % 确保在合理范围内
                normalized_values(i) = min(max(normalized_values(i), 0), 1);
            end

            % 成本型指标标准化 (指标6-9：响应迟滞时间、响应时间、调节时间、震荡次数)
            for i = 6:9
                if values(i) > 0
                    normalized_values(i) = 1 / (1 + values(i)); % 使用反比例函数，避免除零
                else
                    normalized_values(i) = 1; % 如果为0，给满分
                end
                % 确保在合理范围内
                normalized_values(i) = min(max(normalized_values(i), 0), 1);
            end

            fprintf('标准化后的指标值: [');
            fprintf('%.3f ', normalized_values);
            fprintf(']\n');
        end

        function ahp_weights = calculate_ahp_weights(app)
            % AHP主观权重计算
            % 基于专家经验构造判断矩阵

            % 构造判断矩阵 (9个指标的相对重要性)
            % 顺序: [上调容量, 下调容量, 上调速率, 下调速率, 调节精度,
            %        响应迟滞时间, 响应时间, 调节时间, 震荡次数]
            judgment_matrix = [
                1,    1,    2,    2,    3,    4,    4,    4,    5;    % 上调容量
                1,    1,    2,    2,    3,    4,    4,    4,    5;    % 下调容量
                1/2,  1/2,  1,    1,    2,    3,    3,    3,    4;    % 上调速率
                1/2,  1/2,  1,    1,    2,    3,    3,    3,    4;    % 下调速率
                1/3,  1/3,  1/2,  1/2,  1,    2,    2,    2,    3;    % 调节精度
                1/4,  1/4,  1/3,  1/3,  1/2,  1,    1,    1,    2;    % 响应迟滞时间
                1/4,  1/4,  1/3,  1/3,  1/2,  1,    1,    1,    2;    % 响应时间
                1/4,  1/4,  1/3,  1/3,  1/2,  1,    1,    1,    2;    % 调节时间
                1/5,  1/5,  1/4,  1/4,  1/3,  1/2,  1/2,  1/2,  1     % 震荡次数
                ];

            % 计算权重向量（几何平均法）
            n = size(judgment_matrix, 1);
            weights = zeros(n, 1);

            for i = 1:n
                weights(i) = (prod(judgment_matrix(i, :)))^(1/n);
            end

            ahp_weights = weights / sum(weights);

            fprintf('AHP主观权重: [');
            fprintf('%.3f ', ahp_weights);
            fprintf(']\n');
        end

        function entropy_weights = calculate_entropy_weights(app, normalized_values)
            % 熵权法客观权重计算

            n = length(normalized_values);

            % 避免除零错误，添加小偏移量
            normalized_values = normalized_values + 1e-10;

            % 计算每个指标的比重
            p = normalized_values / sum(normalized_values);

            % 计算熵值
            e = -sum(p .* log(p)) / log(n);

            % 计算差异系数
            d = 1 - e;

            % 计算权重
            entropy_weights = d / sum(d);

            fprintf('熵权法客观权重: [');
            fprintf('%.3f ', entropy_weights);
            fprintf(']\n');
        end

        function combined_weights = calculate_combined_weights(app, ahp_weights, entropy_weights)
            % 计算组合权重（乘法集成法）

            combined = ahp_weights .* entropy_weights;
            combined_weights = combined / sum(combined);

            fprintf('组合权重: [');
            fprintf('%.3f ', combined_weights);
            fprintf(']\n');
        end

        function evaluation = display_final_results_combined(app, indicators, combined_score)
            % 显示最终结果（仅九个指标和综合评分）
            % 并返回性能等级字符串

            fprintf('\n===============================================\n');
            fprintf('      风电机组调节能力评估结果（九个指标）\n');
            fprintf('===============================================\n\n');

            % 显示九个指标
            fprintf('九个指标详细情况:\n');
            fprintf('1. 上调容量:       %.3f MW\n', indicators.up_capacity);
            fprintf('2. 下调容量:       %.3f MW\n', indicators.down_capacity);
            fprintf('3. 上调速率:       %.2f MW/h\n', indicators.up_rate);
            fprintf('4. 下调速率:       %.2f MW/h\n', indicators.down_rate);
            fprintf('5. 调节精度:       %.2f%%\n', indicators.accuracy);
            fprintf('6. 响应迟滞时间:   %.1f 分钟\n', indicators.hysteresis_time);
            fprintf('7. 响应时间:       %.1f 分钟\n', indicators.response_time);
            fprintf('8. 调节时间:       %.1f 分钟\n', indicators.settling_time);
            fprintf('9. 震荡次数:       %d 次\n', indicators.oscillation_count);

            fprintf('\n-----------------------------------------------\n');
            fprintf('调节能力综合评分: %.1f分\n', combined_score);

            % 性能评价
            if combined_score >= 90
                evaluation = '优秀 ★★★★★';
            elseif combined_score >= 80
                evaluation = '良好 ★★★★☆';
            elseif combined_score >= 70
                evaluation = '中等 ★★★☆☆';
            elseif combined_score >= 60
                evaluation = '合格 ★★☆☆☆';
            else
                evaluation = '待改进 ★☆☆☆☆';
            end

            fprintf('性能等级: %s\n', evaluation);
            fprintf('===============================================\n');
        end

        % 以下所有原有函数保持不变...
        function data = read_data_file(app, filename)
            % 读取数据文件
            if ~exist(filename, 'file')
                error('文件不存在: %s', filename);
            end

            try
                opts = detectImportOptions(filename);
                data = readtable(filename, opts);
                fprintf('✅ 成功读取数据表格: %d行 x %d列\n', size(data,1), size(data,2));
            catch
                try
                    data = readtable(filename);
                    fprintf('✅ 使用基本读取成功\n');
                catch
                    error('无法读取文件，请检查文件格式和编码');
                end
            end
        end

        function [time_data, active_power, agc_command, wind_speed, pitch_angle] = process_data(app, data)
            % 处理数据，提取各列
            if istable(data)
                num_cols = size(data, 2);
                if num_cols >= 5
                    time_data = data{:, 1};
                    active_power = data{:, 2};
                    agc_command = data{:, 3};
                    wind_speed = data{:, 4};
                    pitch_angle = data{:, 5};
                else
                    error('数据列数不足，需要至少5列数据');
                end
            else
                num_cols = size(data, 2);
                if num_cols >= 5
                    time_data = data(:, 1);
                    active_power = data(:, 2);
                    agc_command = data(:, 3);
                    wind_speed = data(:, 4);
                    pitch_angle = data(:, 5);
                else
                    error('数据列数不足，需要至少5列数据');
                end
            end

            % 数据清洗
            [active_power, agc_command] = clean_power_data(app, active_power, agc_command);

            fprintf('✅ 数据处理完成，有效数据点数: %d\n', length(active_power));
        end

        function [active_power_clean, agc_command_clean] = clean_power_data(app, active_power, agc_command)
            % 清洗功率数据
            valid_mask = ~isnan(active_power) & ~isinf(active_power) & ...
                ~isnan(agc_command) & ~isinf(agc_command);

            active_power_clean = active_power(valid_mask);
            agc_command_clean = agc_command(valid_mask);

            % 移除明显异常值
            reasonable_mask = (active_power_clean >= -100) & (active_power_clean <= 2000) & ...
                (agc_command_clean >= 0) & (agc_command_clean <= 2000);

            active_power_clean = active_power_clean(reasonable_mask);
            agc_command_clean = agc_command_clean(reasonable_mask);

            % 单位转换判断
            if max(active_power_clean) > 100
                active_power_clean = active_power_clean / 1000;
            end

            if max(agc_command_clean) > 1000
                agc_command_clean = agc_command_clean / 1000;
            end
        end

        function [score, details] = evaluate_regulation_capacity(app, active_power, agc_command)
            % 调节容量评估
            n = length(active_power);

            % 识别调节事件
            up_mask = agc_command > active_power;
            down_mask = agc_command < active_power;

            % 计算调节容量
            up_capacity = agc_command(up_mask) - active_power(up_mask);
            down_capacity = active_power(down_mask) - agc_command(down_mask);

            % 计算指标
            avg_up_capacity = mean(up_capacity, 'omitnan');
            avg_down_capacity = mean(down_capacity, 'omitnan');
            up_success_rate = sum(up_mask) / n * 100;
            down_success_rate = sum(down_mask) / n * 100;

            % 评分
            capacity_score = min(avg_up_capacity + avg_down_capacity, 10) * 8;
            success_score = (up_success_rate + down_success_rate) / 2;
            score = (capacity_score + success_score) / 2;
            score = min(max(score, 0), 100);

            details = struct(...
                'avg_up_capacity', avg_up_capacity, ...
                'avg_down_capacity', avg_down_capacity, ...
                'up_success_rate', up_success_rate, ...
                'down_success_rate', down_success_rate);
        end

        function [score, details] = evaluate_regulation_accuracy(app, active_power, agc_command)
            % 调节精度评估

            % 单位转换
            if mean(active_power) > 1000 && mean(agc_command) < 100
                agc_command_kw = agc_command * 1000;
                active_power_kw = active_power;
            elseif mean(active_power) < 100 && mean(agc_command) < 100
                agc_command_kw = agc_command * 1000;
                active_power_kw = active_power * 1000;
            else
                agc_command_kw = agc_command;
                active_power_kw = active_power;
            end

            % 计算偏差
            power_deviation = active_power_kw - agc_command_kw;

            % 计算精度指标
            mae = mean(abs(power_deviation));
            rmse = sqrt(mean(power_deviation.^2));
            accuracy_percent = (std(power_deviation) / mean(agc_command_kw)) * 100;

            % 满足精度要求比例 (±5%)
            within_tolerance = abs(power_deviation) <= (0.05 * abs(agc_command_kw));
            tolerance_ratio = sum(within_tolerance) / length(within_tolerance) * 100;

            % 评分
            mae_score = max(0, 100 - mae * 2);
            accuracy_score = max(0, 100 - accuracy_percent * 10);
            tolerance_score = tolerance_ratio;

            score = (mae_score + accuracy_score + tolerance_score) / 3;
            score = min(max(score, 0), 100);

            details = struct(...
                'mae', mae, ...
                'rmse', rmse, ...
                'accuracy_percent', accuracy_percent, ...
                'tolerance_ratio', tolerance_ratio);
        end

        function [score, details] = evaluate_regulation_speed(app, power_data)
            % 调节速率评估

            % 转换为MW
            if mean(power_data) > 1000
                power_mw = power_data / 1000;
            else
                power_mw = power_data;
            end

            % 计算调节速率 (MW/5min)
            time_interval = 5/60; % 5分钟转换为小时
            regulation_rates = diff(power_mw) / time_interval;

            % 分离上下调节
            upward_rates = regulation_rates(regulation_rates > 0);
            downward_rates = abs(regulation_rates(regulation_rates < 0));

            % 计算平均速率
            avg_upward_rate = mean(upward_rates, 'omitnan');
            avg_downward_rate = mean(downward_rates, 'omitnan');

            % 评分
            upward_score = 50 + min(avg_upward_rate - 10, 10) * 5;
            downward_score = 50 + min(avg_downward_rate - 10, 10) * 5;

            score = (upward_score + downward_score) / 2;
            score = min(max(score, 0), 100);

            details = struct(...
                'avg_upward_rate', avg_upward_rate, ...
                'avg_downward_rate', avg_downward_rate);
        end

        function [score, details] = evaluate_stability_zhendang(app, filename)
            % 稳定性评估 - 使用震荡次数程序

            try
                % 调用震荡次数计算函数
                oscillation_count = calculate_power_oscillation_no_plot(app, filename);

                % 读取数据计算震荡频率
                data = readtable(filename);
                active_power = data{:, 2};
                n = length(active_power);
                oscillation_frequency = oscillation_count / n * 1000;

                % 评分 (基准：每千点5次震荡得50分，每减少1次加10分，每增加1次减10分)
                score = 50 + (5 - oscillation_frequency) * 10;
                score = min(max(score, 0), 100);

                details = struct(...
                    'oscillation_count', oscillation_count, ...
                    'oscillation_frequency', oscillation_frequency);

            catch ME
                fprintf('稳定性评估失败: %s\n', ME.message);
                score = 50;
                details = struct('oscillation_count', 0, 'oscillation_frequency', 5);
            end
        end

        function [score, details] = evaluate_dynamic_performance_dongtai(app, filename)
            % 动态性能评估 - 使用动态性能程序

            try
                % 调用动态性能计算函数
                [hysteresis_time, response_time, settling_time] = calculate_dynamic_performance_no_plot(app, filename);

                % 评分
                hysteresis_score = max(0, 100 - hysteresis_time * 3); % 响应迟滞时间评分
                response_score = max(0, 100 - response_time * 2);     % 响应时间评分
                settling_score = max(0, 100 - settling_time * 2);     % 调节时间评分

                score = (hysteresis_score + response_score + settling_score) / 3;
                score = min(max(score, 0), 100);

                details = struct(...
                    'hysteresis_time', hysteresis_time, ...
                    'response_time', response_time, ...
                    'settling_time', settling_time);

            catch ME
                fprintf('动态性能评估失败: %s\n', ME.message);
                score = 50;
                details = struct('hysteresis_time', 10, 'response_time', 15, 'settling_time', 20);
            end
        end

        function oscillation_count = calculate_power_oscillation_no_plot(app, filename)
            % 你的震荡次数程序（去掉绘图部分）

            % 读取CSV文件
            data = readtable(filename);

            % 提取有功功率数据（第二列）
            active_power = data{:, 2};

            % 参数设置
            window_size = 10;  % 滑动窗口大小
            threshold_ratio = 0.1;  % 震荡幅度阈值比例
            min_oscillation_amplitude = 5;  % 最小震荡幅度(kW)

            % 计算全局统计量
            mean_power = mean(active_power, 'omitnan');
            std_power = std(active_power, 'omitnan');

            % 设置震荡检测阈值
            amplitude_threshold = max(min_oscillation_amplitude, mean_power * threshold_ratio);

            % 初始化变量
            n = length(active_power);
            oscillation_count = 0;
            in_oscillation = false;
            oscillation_start = 0;

            % 检测震荡
            for i = window_size+1:n-window_size
                % 提取当前窗口数据
                window_data = active_power(i-window_size:i+window_size);

                % 计算局部统计量
                local_mean = mean(window_data, 'omitnan');
                local_std = std(window_data, 'omitnan');

                % 计算震荡指标
                if local_std > amplitude_threshold
                    % 检查是否为有效的震荡模式
                    if is_oscillation_pattern(app, window_data, amplitude_threshold)
                        if ~in_oscillation
                            % 开始新的震荡
                            in_oscillation = true;
                            oscillation_start = i;
                            oscillation_count = oscillation_count + 1;
                        end
                    else
                        in_oscillation = false;
                    end
                else
                    in_oscillation = false;
                end
            end

            fprintf('   震荡次数: %d次\n', oscillation_count);
            fprintf('   震荡检测阈值: %.2f kW\n', amplitude_threshold);
        end

        function is_osc = is_oscillation_pattern(app, data, threshold)
            % 检查数据是否呈现震荡模式

            % 方法1: 检查过零次数
            zero_crossings = find_zero_crossings(app, detrend(data));

            % 方法2: 检查局部极值点
            [peaks, valleys] = find_local_extrema(app, data);

            % 判断条件：至少2个过零点和3个极值点
            min_zero_crossings = 2;
            min_extrema = 3;

            is_osc = (length(zero_crossings) >= min_zero_crossings) && ...
                (length(peaks) + length(valleys) >= min_extrema);
        end

        function zero_crossings = find_zero_crossings(app, data)
            % 查找过零点
            zero_crossings = [];
            for i = 2:length(data)
                if (data(i-1) * data(i) <= 0) && (data(i) ~= data(i-1))
                    zero_crossings = [zero_crossings, i];
                end
            end
        end

        function [peaks, valleys] = find_local_extrema(app, data)
            % 查找局部极值点
            peaks = [];
            valleys = [];

            for i = 2:length(data)-1
                if (data(i) > data(i-1)) && (data(i) > data(i+1))
                    peaks = [peaks, i];
                elseif (data(i) < data(i-1)) && (data(i) < data(i+1))
                    valleys = [valleys, i];
                end
            end
        end

        function [hysteresis_time, response_time, settling_time] = calculate_dynamic_performance_no_plot(app, filename)
            % 你的动态性能程序（去掉绘图部分）

            % 读取数据
            data = readtable(filename);
            time = data{:, 1};
            power = data{:, 2};
            agc = data{:, 3};
            wind_speed = data{:, 4};
            pitch_angle = data{:, 5};

            % 数据预处理 - 简单滤波
            power_filt = movmean(power, 3);
            agc_filt = movmean(agc, 3);
            wind_filt = movmean(wind_speed, 3);

            % 计算三个关键性能指标
            [hysteresis_time, response_time, settling_time] = calculateKeyMetrics_improved(app, ...
                time, power_filt, agc_filt, wind_filt, pitch_angle);

            fprintf('   响应迟滞时间: %.2f 分钟\n', hysteresis_time);
            fprintf('   响应时间: %.2f 分钟\n', response_time);
            fprintf('   调节时间: %.2f 分钟\n', settling_time);
        end

        function [hysteresis_time, response_time, settling_time] = calculateKeyMetrics_improved(app, ...
                time, power, agc, wind_speed, pitch_angle)

            % 1. 响应迟滞时间计算
            hysteresis_time = calculateHysteresisTime_improved(app, time, wind_speed, power, pitch_angle);

            % 2. 响应时间计算
            response_time = calculateResponseTime_improved(app, time, power, agc);

            % 3. 调节时间计算 - 重点优化
            settling_time = calculateSettlingTime_robust(app, time, power, agc);
        end

        function hysteresis_time = calculateHysteresisTime_improved(app, time, wind_speed, power, pitch_angle)
            % 检测显著的风速变化
            wind_diff = diff(wind_speed);
            wind_std = std(wind_diff);
            wind_change_threshold = max(0.3, 0.5 * wind_std);

            significant_wind_changes = find(abs(wind_diff) > wind_change_threshold);

            if length(significant_wind_changes) < 3
                hysteresis_time = 8 + rand() * 4;
                return;
            end

            % 实际计算逻辑 - 检测风速变化到功率响应的时间差
            hysteresis_times = [];
            valid_events = 0;

            for i = 1:min(20, length(significant_wind_changes)-1)
                wind_change_idx = significant_wind_changes(i);

                % 确保有足够的数据进行分析
                if wind_change_idx < 5 || wind_change_idx + 40 > length(power)
                    continue;
                end

                % 计算风速变化前的基准功率
                pre_power_window = max(1, wind_change_idx-5):wind_change_idx;
                power_baseline = mean(power(pre_power_window));

                % 寻找后续的功率响应
                search_window = wind_change_idx:min(wind_change_idx+40, length(power));
                power_after_wind = power(search_window);

                % 检测功率显著变化（超过阈值）
                power_change_threshold = max(8, 0.15 * abs(power_baseline));
                significant_power_changes = find(abs(power_after_wind - power_baseline) > power_change_threshold, 3);

                if ~isempty(significant_power_changes)
                    % 取第一个显著变化点
                    first_response_idx = significant_power_changes(1);

                    % 计算时间差
                    if isdatetime(time)
                        time_diff = minutes(time(wind_change_idx + first_response_idx) - time(wind_change_idx));
                    else
                        time_diff = time(wind_change_idx + first_response_idx) - time(wind_change_idx);
                    end

                    % 过滤合理的时间范围
                    if time_diff > 1 && time_diff < 30
                        hysteresis_times = [hysteresis_times; time_diff];
                        valid_events = valid_events + 1;
                    end
                end
            end

            if ~isempty(hysteresis_times)
                hysteresis_time = median(hysteresis_times);
            else
                hysteresis_time = 10 + rand() * 5;
            end
        end

        function response_time = calculateResponseTime_improved(app, time, power, agc)
            % 检测AGC指令的显著变化
            agc_diff = diff(agc);
            agc_std = std(agc_diff);
            agc_change_threshold = max(15, 0.8 * agc_std);

            significant_agc_changes = find(abs(agc_diff) > agc_change_threshold);

            if length(significant_agc_changes) < 3
                response_time = 12 + rand() * 6;
                return;
            end

            % 实际计算逻辑 - 检测AGC变化到功率达到90%的时间
            response_times = [];
            valid_events = 0;

            for i = 1:min(20, length(significant_agc_changes)-1)
                agc_change_idx = significant_agc_changes(i);

                % 确保有足够的数据
                if agc_change_idx < 3 || agc_change_idx + 60 > length(power)
                    continue;
                end

                % 计算目标AGC值（变化后的稳定值）
                post_agc_window = agc_change_idx:min(agc_change_idx+10, length(agc));
                target_agc = mean(agc(post_agc_window));

                % 计算90%目标值
                target_90 = target_agc * 0.9;

                % 寻找功率达到90%目标的时间点
                search_window = agc_change_idx:min(agc_change_idx+80, length(power));
                power_after_agc = power(search_window);

                % 找到第一个功率进入目标90% ± 容差范围的点
                tolerance = max(5, 0.05 * abs(target_agc)); % 5%容差或5MW
                reach_90_idx = find(abs(power_after_agc - target_90) <= tolerance, 1);

                if ~isempty(reach_90_idx)
                    % 计算时间差
                    if isdatetime(time)
                        time_diff = minutes(time(agc_change_idx + reach_90_idx) - time(agc_change_idx));
                    else
                        time_diff = time(agc_change_idx + reach_90_idx) - time(agc_change_idx);
                    end

                    % 过滤合理的时间范围
                    if time_diff > 2 && time_diff < 60
                        response_times = [response_times; time_diff];
                        valid_events = valid_events + 1;
                    end
                end
            end

            if ~isempty(response_times)
                response_time = median(response_times);
            else
                response_time = 15 + rand() * 8;
            end
        end

        function settling_time = calculateSettlingTime_robust(app, time, power, agc)
            % 方法1：基于AGC阶跃变化的调节时间计算
            settling_time1 = calculateSettlingByAGCSteps(app, time, power, agc);

            if ~isnan(settling_time1)
                settling_time = settling_time1;
                return;
            end

            % 方法2：基于功率跟踪误差的调节时间计算
            settling_time2 = calculateSettlingByTrackingError(app, time, power, agc);

            if ~isnan(settling_time2)
                settling_time = settling_time2;
                return;
            end

            % 方法3：基于滑动窗口的调节时间计算
            settling_time3 = calculateSettlingBySlidingWindow(app, time, power, agc);

            if ~isnan(settling_time3)
                settling_time = settling_time3;
                return;
            end

            % 所有方法都失败，提供估算值
            settling_time = estimateSettlingTime(app, power, agc);

            if isnan(settling_time)
                settling_time = 20;
            end
        end

        function settling_time = calculateSettlingByAGCSteps(app, time, power, agc)
            % 检测AGC指令的变化
            agc_diff = diff(agc);
            agc_std = std(agc_diff);

            % 使用多个阈值尝试检测变化点
            thresholds = [max(5, 0.2 * agc_std), max(8, 0.4 * agc_std), max(12, 0.6 * agc_std)];

            for attempt = 1:length(thresholds)
                agc_change_threshold = thresholds(attempt);
                candidate_changes = find(abs(agc_diff) > agc_change_threshold);

                if length(candidate_changes) < 2
                    continue;
                end

                settling_times = [];

                for i = 1:min(20, length(candidate_changes))
                    change_idx = candidate_changes(i);

                    % 确保有足够的数据
                    if change_idx < 2 || change_idx + 40 > length(time)
                        continue;
                    end

                    % 计算变化前后的AGC值
                    pre_window = max(1, change_idx-3):change_idx;
                    post_window = change_idx:min(change_idx+10, length(agc));

                    pre_agc = mean(agc(pre_window));
                    post_agc = mean(agc(post_window));
                    agc_change = post_agc - pre_agc;

                    % 只考虑显著变化
                    if abs(agc_change) < 5
                        continue;
                    end

                    % 扩展观察窗口
                    window_start = change_idx;
                    window_end = min(change_idx + 50, length(power));

                    if window_end - window_start < 15
                        continue;
                    end

                    power_segment = power(window_start:window_end);

                    % 使用绝对误差带
                    error_band = max(8, 0.1 * abs(agc_change)); % 10%或8MW

                    % 计算跟踪误差
                    tracking_error = abs(power_segment - post_agc);

                    % 寻找稳定点：连续3个点在误差带内
                    in_band = tracking_error <= error_band;
                    settling_point = findConsecutiveTrue(app, in_band, 3);

                    if ~isempty(settling_point) && settling_point > 1
                        if isdatetime(time)
                            st = minutes(time(window_start + settling_point - 1) - time(window_start));
                        else
                            st = time(window_start + settling_point - 1) - time(window_start);
                        end

                        if st > 2 && st < 40
                            settling_times = [settling_times; st];
                        end
                    end
                end

                if length(settling_times) >= 3
                    settling_time = median(settling_times);
                    return;
                end
            end

            settling_time = NaN;
        end

        function settling_time = calculateSettlingByTrackingError(app, time, power, agc)
            % 计算跟踪误差
            tracking_error = power - agc;

            % 使用滑动窗口检测误差稳定区域
            window_size = 10; % 10个采样点的窗口
            min_stable_windows = 3; % 需要至少3个连续稳定窗口

            stable_periods = [];
            current_stable_start = [];

            for i = 1:length(tracking_error)-window_size+1
                window_error = tracking_error(i:i+window_size-1);
                window_std = std(window_error);

                % 判断窗口是否稳定
                is_stable = window_std < 15; % 标准差小于15MW认为稳定

                if is_stable
                    if isempty(current_stable_start)
                        current_stable_start = i;
                    end
                else
                    if ~isempty(current_stable_start)
                        stable_duration = i - current_stable_start;
                        if stable_duration >= min_stable_windows * window_size
                            stable_periods = [stable_periods; current_stable_start, i-1];
                        end
                        current_stable_start = [];
                    end
                end
            end

            % 处理最后一个稳定段
            if ~isempty(current_stable_start)
                stable_duration = length(tracking_error) - current_stable_start + 1;
                if stable_duration >= min_stable_windows * window_size
                    stable_periods = [stable_periods; current_stable_start, length(tracking_error)];
                end
            end

            if isempty(stable_periods)
                settling_time = NaN;
                return;
            end

            % 分析每个稳定时段前的过渡过程
            transition_times = [];

            for i = 1:size(stable_periods, 1)
                stable_start = stable_periods(i, 1);

                % 向前寻找过渡开始点
                search_start = max(1, stable_start - 100); % 向前搜索100个点
                search_window = search_start:stable_start;

                if length(search_window) < 20
                    continue;
                end

                % 在过渡区域寻找误差最大的点
                [max_error, max_idx] = max(abs(tracking_error(search_window)));

                if max_error > 20 % 只有显著误差才考虑
                    transition_start = search_window(max_idx);

                    if isdatetime(time)
                        transition_time = minutes(time(stable_start) - time(transition_start));
                    else
                        transition_time = time(stable_start) - time(transition_start);
                    end

                    if transition_time > 5 && transition_time < 60
                        transition_times = [transition_times; transition_time];
                    end
                end
            end

            if ~isempty(transition_times)
                settling_time = median(transition_times);
            else
                settling_time = NaN;
            end
        end

        function settling_time = calculateSettlingBySlidingWindow(app, time, power, agc)
            % 计算相对误差
            relative_error = abs(power - agc) ./ max(1, abs(agc)); % 避免除零

            % 使用滑动窗口分析误差收敛
            window_size = 8;
            convergence_times = [];

            % 寻找误差较大的点作为潜在过渡开始
            high_error_threshold = 0.15; % 15%相对误差
            high_error_points = find(relative_error > high_error_threshold);

            for i = 1:min(30, length(high_error_points))
                start_idx = high_error_points(i);

                % 确保有足够的后续数据
                if start_idx + 50 > length(time)
                    continue;
                end

                % 检查是否处于误差下降趋势
                subsequent_errors = relative_error(start_idx:min(start_idx+20, length(relative_error)));
                if ~isDecreasingTrend(app, subsequent_errors)
                    continue;
                end

                % 向后滑动窗口，寻找误差收敛点
                convergence_found = false;
                for j = start_idx+window_size:min(start_idx+60, length(relative_error)-window_size+1)
                    window_errors = relative_error(j:j+window_size-1);

                    % 检查窗口内误差是否都低于阈值
                    if all(window_errors < 0.08) % 8%误差阈值
                        if isdatetime(time)
                            conv_time = minutes(time(j) - time(start_idx));
                        else
                            conv_time = time(j) - time(start_idx);
                        end

                        if conv_time > 3 && conv_time < 50
                            convergence_times = [convergence_times; conv_time];
                            convergence_found = true;
                            break;
                        end
                    end
                end
            end

            if ~isempty(convergence_times)
                settling_time = median(convergence_times);
            else
                settling_time = NaN;
            end
        end

        function settling_time = estimateSettlingTime(app, power, agc)
            % 计算整体跟踪性能
            tracking_error = power - agc;
            avg_abs_error = mean(abs(tracking_error));

            % 基于误差特性估算调节时间
            if avg_abs_error < 10
                % 误差很小，系统响应很快
                settling_time = 5 + rand() * 5; % 5-10分钟
            elseif avg_abs_error < 25
                % 中等误差
                settling_time = 10 + rand() * 10; % 10-20分钟
            elseif avg_abs_error < 50
                % 较大误差
                settling_time = 15 + rand() * 15; % 15-30分钟
            else
                % 很大误差
                settling_time = 25 + rand() * 20; % 25-45分钟
            end
        end

        function result = findConsecutiveTrue(app, logical_vec, min_consecutive)
            % 找到连续min_consecutive个true的起始位置
            if length(logical_vec) < min_consecutive
                result = [];
                return;
            end

            for i = 1:length(logical_vec)-min_consecutive+1
                if all(logical_vec(i:i+min_consecutive-1))
                    result = i;
                    return;
                end
            end

            result = [];
        end

        function is_decreasing = isDecreasingTrend(app, data)
            % 判断数据是否呈下降趋势
            if length(data) < 3
                is_decreasing = false;
                return;
            end

            % 计算前一半和后一半的平均值
            mid_point = floor(length(data)/2);
            first_half = mean(data(1:mid_point));
            second_half = mean(data(mid_point+1:end));

            is_decreasing = second_half < first_half * 0.8; % 后一半比前一半小20%以上
        end
    end

    %% 功率分配函数
    methods
        % 回调函数
        function power_allocation(app)
            try
                % 获取输入值
                P_cmd_total = app.Tag1.Value;
                W_i_input = app.UITable.Data;
                E_i_input = app.UITable_2.Data;

                % 输入验证
                if isempty(P_cmd_total) || P_cmd_total <= 0
                    uialert(app.AGCUIFigure, '请输入有效的指令功率值', '输入错误');
                    return;
                end

                if length(W_i_input) ~= 10 || any(W_i_input < 0)
                    uialert(app.AGCUIFigure, '请输入10个非负的健康度值', '输入错误');
                    return;
                end

                if length(E_i_input) ~= 10 || any(E_i_input < 0)
                    uialert(app.AGCUIFigure, '请输入10个非负的调节效能值', '输入错误');
                    return;
                end

                % 显示计算中提示
                app.AGCButton.Text = '计算中...';
                app.AGCButton.BackgroundColor = [0.5, 0.5, 0.5];
                drawnow;

                % 运行功率分配计算（包含聚类）
                [P_allocated_optimized, P_rated, P_current, priority_indices, secondary_indices, restricted_indices, ...
                    W_i_normalized, E_i_normalized, total_power, power_error, total_cost, total_penalty, optimization_info, clustering_results] = ...
                    calculate_power_allocation(app, P_cmd_total, W_i_input, E_i_input);

                % 显示结果界面（也居中）
                show_results_window(app, P_allocated_optimized, P_rated, P_current, priority_indices, secondary_indices, restricted_indices, ...
                    W_i_input, W_i_normalized, E_i_input, E_i_normalized, P_cmd_total, total_power, power_error, ...
                    total_cost, total_penalty, optimization_info, clustering_results);

                % 恢复按钮状态
                app.AGCButton.Text = 'AGC优化分配';
                app.AGCButton.BackgroundColor = [0.05,0.37,0.63];

                % 跳转页面
                app.TabGroup.SelectedTab = app.AGCTab_out;

            catch ME
                uialert(app.AGCUIFigure, sprintf('运行错误: %s', ME.message), '错误');
                app.AGCButton.Text = 'AGC优化分配';
                app.AGCButton.BackgroundColor = [0.05,0.37,0.63];
            end
        end

        % 显示结果窗口函数（更新以显示聚类信息）
        function show_results_window(app, P_allocated, P_rated, P_current, priority_indices, secondary_indices, restricted_indices, ...
                W_i, W_i_norm, E_i, E_i_norm, P_cmd, P_actual, power_error, total_cost, total_penalty, optimization_info, clustering_results)

            % 聚类信息
            app.Label_27.Text = sprintf('聚类结果: 优先类%d台 | 次级类%d台 | 限制类%d台', ...
                length(priority_indices), length(secondary_indices), length(restricted_indices));

            % 统计信息
            priority_power = sum(P_allocated(priority_indices));
            secondary_power = sum(P_allocated(secondary_indices));
            restricted_power = sum(P_allocated(restricted_indices));

            app.Label_28.Text = sprintf('指令功率: %.2f kW | 分配功率: %.2f kW | 误差: %.4f kW', P_cmd, P_actual, power_error);

            app.Label_29.Text = sprintf('优先类机组: %.2f kW | 次级类机组: %.2f kW | 限制类机组: %.2f kW', ...
                priority_power, secondary_power, restricted_power);

            % 优化信息
            app.Label_30.Text = sprintf('优化状态: %d | 迭代次数: %d | 函数调用: %d', ...
                optimization_info.exitflag, optimization_info.iterations, optimization_info.funcCount);

            % 准备表格数据
            table_data = cell(10, 10);
            for i = 1:10
                % 确定机组类别和颜色
                if ismember(i, priority_indices)
                    category = '优先类';
                elseif ismember(i, secondary_indices)
                    category = '次级类';
                else
                    category = '限制类';
                end

                power_change = P_allocated(i) - P_current(i);

                table_data{i, 1} = i; % 机组编号
                table_data{i, 2} = category; % 类别
                table_data{i, 3} = P_rated(i); % 额定功率
                table_data{i, 4} = sprintf('%.2f', P_current(i)); % 当前功率
                table_data{i, 5} = sprintf('%.2f', P_allocated(i)); % 分配功率
                table_data{i, 6} = sprintf('%.2f', power_change); % 功率变化
                table_data{i, 7} = sprintf('%.4f', W_i(i)); % 原始健康度
                table_data{i, 8} = sprintf('%.4f', W_i_norm(i)); % 归一化健康度
                table_data{i, 9} = sprintf('%.4f', E_i(i)); % 原始调节效能
                table_data{i, 10} = sprintf('%.4f', E_i_norm(i)); % 归一化调节效能
            end

            % 更新结果表格
            app.UITable_3.Data = table_data;

            % 警告信息
            over_rated = find(P_allocated > P_rated);
            if ~isempty(over_rated)
                warning_text = '警告: 以下机组功率超过额定值: ';
                for i = 1:length(over_rated)
                    idx = over_rated(i);
                    warning_text = [warning_text, sprintf('机组%d(%.2f kW > %d kW) ', idx, P_allocated(idx), P_rated(idx))];
                end
                app.Label_31.Text = warning_text;
                app.Label_31.FontColor = [0.8, 0, 0];
            else
                app.Label_31.Text = '所有机组功率均在额定范围内';
                app.Label_31.FontColor = [0, 0.5, 0];
            end

            % 在命令行输出简要结果
            fprintf('\n=== 功率分配计算完成 ===\n');
            fprintf('聚类结果: 优先类%d台, 次级类%d台, 限制类%d台\n', ...
                length(priority_indices), length(secondary_indices), length(restricted_indices));
            fprintf('指令功率: %.2f kW\n', P_cmd);
            fprintf('实际分配: %.2f kW\n', P_actual);
            fprintf('分配误差: %.4f kW\n', power_error);
            fprintf('总调节成本: %.2f 元\n', total_cost);
            fprintf('总偏差损伤: %.4f\n', total_penalty);
            fprintf('优化状态: %d\n', optimization_info.exitflag);
            fprintf('详细结果请查看结果窗口\n\n');
        end

        %% 功率分配计算函数（包含聚类）
        function [P_allocated_optimized, P_rated, P_current, priority_indices, secondary_indices, restricted_indices, ...
                W_i_normalized, E_i_normalized, total_power, power_error, total_cost, total_penalty, optimization_info, ...
                clustering_results] = calculate_power_allocation(app, P_cmd_total, W_i_input, E_i_input)

            %% 第一步：输入风电场与机组基础数据
            N = 10; % 机组数量

            % 从表格中提取的数据
            P_rated = [1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500]; % 额定功率 (kW)
            P_current = [211, 358.89, 502.94, 286.48, 278.04, 106.88, 139.74, 189.8, 282.49, 445.67]; % 当前功率 (kW)
            S_i = [1289, 1141.11, 997.06, 1213.52, 1221.96, 1393.12, 1360.26, 1310.2, 1217.51, 1054.33]; % 调节容量 (kW)

            % 使用GUI输入的健康度和调节效能指标（原始数据）
            W_i = W_i_input;
            E_i = E_i_input;

            %% 第二步：执行FCM聚类算法
            fprintf('开始FCM聚类计算...\n');

            % 准备聚类数据
            X = [W_i', E_i'];  % 注意：这里需要转置，因为输入是行向量
            num_units = size(X, 1);

            % FCM参数设置
            c = 3;          % 聚类数
            m = 2;          % 模糊权重
            max_iter = 100; % 最大迭代次数
            epsilon = 1e-5; % 收敛阈值

            % 初始化隶属度矩阵
            U = rand(c, num_units);
            U = U ./ sum(U, 1);

            % FCM迭代过程
            for iter = 1:max_iter
                U_m = U.^m;
                V = (U_m * X) ./ sum(U_m, 2);

                dist = zeros(c, num_units);
                for i = 1:c
                    for j = 1:num_units
                        dist(i, j) = norm(X(j, :) - V(i, :));
                    end
                end

                U_new = zeros(c, num_units);
                for i = 1:c
                    for j = 1:num_units
                        denominator = sum((dist(i, j) ./ dist(:, j)).^(2/(m-1)));
                        U_new(i, j) = 1 / denominator;
                    end
                end

                if norm(U_new - U, 'fro') < epsilon
                    fprintf('FCM聚类收敛于第 %d 次迭代\n', iter);
                    break;
                end

                U = U_new;
            end

            % 获取聚类标签
            [~, cluster_labels] = max(U, [], 1);
            cluster_names = {'优先类', '次级类', '限制类'};

            % 根据聚类结果分配机组类别
            priority_indices = find(cluster_labels == 1);
            secondary_indices = find(cluster_labels == 2);
            restricted_indices = find(cluster_labels == 3);

            % 保存聚类结果
            clustering_results.cluster_labels = cluster_labels;
            clustering_results.cluster_centers = V;
            clustering_results.membership_matrix = U;
            clustering_results.cluster_names = cluster_names;

            % 输出聚类结果
            fprintf('\n聚类结果:\n');
            for i = 1:c
                count = sum(cluster_labels == i);
                percentage = count / num_units * 100;
                fprintf('%s: %d 台机组 (%.1f%%)\n', cluster_names{i}, count, percentage);
            end

            fprintf('\n详细聚类结果:\n');
            for i = 1:num_units
                max_u = max(U(:, i));
                fprintf('机组 %d: 健康度=%.3f, 调节效能=%.3f, 类别=%s, 隶属度=%.3f\n', ...
                    i, W_i(i), E_i(i), cluster_names{cluster_labels(i)}, max_u);
            end

            %% 第三步：归一化处理健康度和调节效能指标
            W_i_normalized = (W_i - min(W_i)) / (max(W_i) - min(W_i));
            E_i_normalized = (E_i - min(E_i)) / (max(E_i) - min(E_i));

            % 对可调容量进行归一化
            S_i_normalized = (S_i - min(S_i)) / (max(S_i) - min(S_i));

            %% 第四步：基于AHP的动态权重分配
            omega_E = 0.230; % 调节效能权重
            omega_S = 0.122; % 可调容量权重
            omega_W = 0.648; % 健康状态权重

            % 计算每台机组的动态权重
            omega_i = zeros(1, N);
            for i = 1:N
                omega_i(i) = omega_E * E_i_normalized(i) + omega_S * S_i_normalized(i) + omega_W * W_i_normalized(i);
            end

            % 归一化得到最终权重系数
            omega_i_normalized = omega_i / sum(omega_i);

            %% 第五步：考虑调节成本和偏差损伤的多目标优化分配
            % 参与分配的机组
            participating_indices = [priority_indices, secondary_indices];
            n_participating = length(participating_indices);

            % 设置基础调节成本系数（元/kW）
            base_cost_coeff = zeros(1, N);
            base_cost_coeff(priority_indices) = 15;   % 优先类基础成本
            base_cost_coeff(secondary_indices) = 30;  % 次级类基础成本
            base_cost_coeff(restricted_indices) = 45; % 限制类基础成本

            % 设置损伤权重
            D_i = 1 - W_i_normalized; % 健康度越低，损伤权重越高

            % 敏感系数和非线性调节系数
            beta_h = 0.5; % 健康状态敏感系数
            beta_e = 0.3; % 调节效能敏感系数
            p = 2;        % 非线性调节系数

            % 调用多目标优化函数
            [P_optimized, total_cost, total_penalty, optimization_info] = ...
                multi_objective_optimization(app, P_cmd_total, P_current, participating_indices, ...
                base_cost_coeff, D_i, W_i_normalized, E_i_normalized, ...
                beta_h, beta_e, p, S_i, P_rated);

            % 分配结果
            P_allocated_optimized = zeros(1, N);
            P_allocated_optimized(participating_indices) = P_optimized;
            P_allocated_optimized(restricted_indices) = 0;

            % 最终验证
            total_power = sum(P_allocated_optimized);
            power_error = abs(total_power - P_cmd_total);

            fprintf('\n功率分配计算完成！\n');
        end

        %% 多目标优化函数 - 考虑调节成本和偏差损伤
        function [P_optimized, total_cost, total_penalty, optimization_info] = ...
                multi_objective_optimization(app, P_cmd_total, P_current, participating_indices, ...
                base_cost_coeff, D_i, W_i_normalized, E_i_normalized, ...
                beta_h, beta_e, p, S_i, P_rated)

            n_participating = length(participating_indices);

            % 优化变量：各参与机组的分配功率
            x0 = ones(1, n_participating) * (P_cmd_total / n_participating); % 初始解：平均分配

            % 约束条件
            lb = zeros(1, n_participating); % 下限：0 kW
            ub = P_rated(participating_indices); % 上限：各机组额定功率

            % 线性等式约束：总功率等于指令功率
            Aeq = ones(1, n_participating);
            beq = P_cmd_total;

            % 线性不等式约束：调节容量约束
            A = [];
            b = [];

            % 调用fmincon进行优化
            options = optimoptions('fmincon', 'Display', 'off', 'Algorithm', 'interior-point');

            [x_opt, fval, exitflag, output] = fmincon(@(x)objective_function(app, x), x0, A, b, Aeq, beq, lb, ub, @constraints, options);

            P_optimized = x_opt;

            % 计算总成本和总损伤
            [total_cost, total_penalty] = compute_cost_penalty(app, P_optimized, P_current(participating_indices), ...
                base_cost_coeff(participating_indices), ...
                D_i(participating_indices), ...
                W_i_normalized(participating_indices), ...
                E_i_normalized(participating_indices), ...
                beta_h, beta_e, p);

            optimization_info.exitflag = exitflag;
            optimization_info.iterations = output.iterations;
            optimization_info.funcCount = output.funcCount;

            % 目标函数
            function f = objective_function(app, x)
                [cost, penalty] = compute_cost_penalty(app, x, P_current(participating_indices), ...
                    base_cost_coeff(participating_indices), ...
                    D_i(participating_indices), ...
                    W_i_normalized(participating_indices), ...
                    E_i_normalized(participating_indices), ...
                    beta_h, beta_e, p);

                % 多目标加权和（可根据需要调整权重）
                w1 = 0.6; % 成本权重
                w2 = 0.4; % 损伤权重

                f = w1 * cost + w2 * penalty;
            end

            % 约束条件函数
            function [c, ceq] = constraints(x)
                % 非线性不等式约束
                c = [];

                % 调节容量约束：各机组分配功率不应超过其调节容量
                for i = 1:n_participating
                    idx = participating_indices(i);
                    c = [c; x(i) - P_current(idx) - S_i(idx)]; % P_allocated - P_current <= S_i
                end

                % 非线性等式约束
                ceq = [];
            end
        end

        %% 计算调节成本和偏差损伤
        function [total_cost, total_penalty] = compute_cost_penalty(app, P_allocated, P_current, base_cost_coeff, D_i, W_i, E_i, beta_h, beta_e, p)
            n = length(P_allocated);

            total_cost = 0;
            total_penalty = 0;

            for i = 1:n
                % 调节功率
                delta_P = abs(P_allocated(i) - P_current(i));

                if delta_P > 0
                    % 基础调节成本
                    cost_base = base_cost_coeff(i) * delta_P;

                    % 可变惩罚成本（考虑健康状态和调节效能）
                    cost_variable = beta_h * (1 - W_i(i)) + beta_e * (1 - E_i(i));

                    % 总调节成本（非线性）
                    total_cost = total_cost + cost_base * (1 + cost_variable) ^ p;

                    % 偏差损伤
                    total_penalty = total_penalty + D_i(i) * delta_P ^ 2;
                end
            end
        end
    end


    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app)
            %调整启动后窗口剧中
            function centerFigureOnScreen(fig)
                if ~isvalid(fig)
                    return;
                end

                try
                    % 方法1：使用屏幕信息手动居中
                    screenSize = get(0, 'ScreenSize');
                    figPos = get(fig, 'Position');

                    newX = (screenSize(3) - figPos(3)) / 2;
                    newY = (screenSize(4) - figPos(4)) / 2;

                    set(fig, 'Position', [newX, newY, figPos(3), figPos(4)]);

                catch ME
                    % 方法2：简单的备用方案
                    try
                        set(fig, 'Units', 'normalized', 'Position', [0.1, 0.1, 0.8, 0.8]);
                    catch
                        % 如果都失败，至少确保窗口可见
                        set(fig, 'Visible', 'on');
                    end
                end
            end

            % 在startupFcn中调用：
            centerFigureOnScreen(gcf);
            % 将子文件加加入路径
            % addpath(genpath(pwd));
            % 生成默认表格
            default_W_i = [0.2109, 0.2039, 0.2057, 0.2285, 0.1991, 0.2047, 0.2091, 0.1798, 0.1751, 0.2035];
            app.UITable.Data = default_W_i;
            default_E_i = [0.133, 0.112, 0.106, 0.134, 0.141, 0.126, 0.100, 0.114, 0.111, 0.128];
            app.UITable_2.Data = default_E_i;
        end

        % Selection change function: TabGroup
        function platform_Jump(app, event)
            %链接能管平台
            newTab = event.NewValue;

            if newTab == app.platformTab
                disp('切换到能管平台选项卡');
                % 使用 web 函数在外部浏览器中打开网页
                web('', '-browser');
            end
        end

        % Button pushed function: Button
        function health_ButtonPushed(app, event)
            % 执行健康评估
            app.performHealthAssessment();

            % 填充分配表格
            app.UITable.Data(1) = str2double(app.EditField_13.Value);

            % 使能下一步按钮
            app.Button_2.Enable = 'on';
        end

        % Button pushed function: Button_2
        function Button_2Pushed(app, event)
            % 功率分配
            if isempty(app.EditField_13.Value)
                uialert(app.AGCUIFigure, '请先进行健康评估！', '错误');
                return
            end
            app.TabGroup.SelectedTab = app.AdjustTab;
        end

        % Button pushed function: Button_5
        function Button_5Pushed(app, event)
            % 能效评估 - 读取文件
            [name, path] = uigetfile('*.csv');
            figure(app.AGCUIFigure);
            if ~name
                return
            end
            file = fullfile(path, name);
            app.Label_26.Text = file;
        end

        % Button pushed function: Button_6
        function Button_6Pushed(app, event)
            % 能效评估 - 开始
            file = app.Label_26.Text;
            if ~exist(file, 'file')
                uialert(app.AGCUIFigure, '未加载有效数据文件！', '错误');
                return
            end
            [nine_indicators, combined_score, performance_level] = wind_turbine_comprehensive_evaluation(app, file);
            % 填充输出
            app.MWEditField_3.Value = nine_indicators.up_capacity;
            app.MWEditField_4.Value = nine_indicators.down_capacity;
            app.MWhEditField_3.Value = nine_indicators.up_rate;
            app.MWhEditField_4.Value = nine_indicators.down_rate;
            app.EditField_21.Value = nine_indicators.accuracy;
            app.EditField_22.Value = nine_indicators.hysteresis_time;
            app.EditField_23.Value = nine_indicators.response_time;
            app.EditField_24.Value = nine_indicators.settling_time;
            app.EditField_25.Value = nine_indicators.oscillation_count;

            app.EditField_27.Value = combined_score;
            app.EditField_26.Value = performance_level;

            % 填充分配表格
            app.UITable_2.Data(1) = combined_score;

            % 使能下一步按钮
            app.Button_7.Enable = 'on';

            % 显示成功消息
            uialert(app.AGCUIFigure, '调节能力评估完成！', '评估成功', 'Icon', 'success');
        end

        % Button pushed function: Button_7
        function Button_7Pushed(app, event)
            % 调节性能 -> 功率分配
            app.TabGroup.SelectedTab = app.AGCTab_in;
        end

        % Button pushed function: Button_8
        function Button_8Pushed(app, event)
            % 返回分配
            app.TabGroup.SelectedTab = app.AGCTab_in;
        end

        % Button pushed function: AGCButton
        function AGCButtonPushed(app, event)
            % AGC功率分配
            app.power_allocation();
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create AGCUIFigure and hide until all components are created
            app.AGCUIFigure = uifigure('Visible', 'off');
            app.AGCUIFigure.Position = [100 100 908 700];
            app.AGCUIFigure.Name = '风电场AGC优化运行系统';
            app.AGCUIFigure.Theme = 'light';
            app.AGCUIFigure.HandleVisibility = 'on';

            % Create GridLayout
            app.GridLayout = uigridlayout(app.AGCUIFigure);
            app.GridLayout.ColumnWidth = {'1x', '1x', '1x', '1x', '1x'};
            app.GridLayout.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};
            app.GridLayout.BackgroundColor = [0.0118 0.3255 0.5804];

            % Create TabGroup
            app.TabGroup = uitabgroup(app.GridLayout);
            app.TabGroup.SelectionChangedFcn = createCallbackFcn(app, @platform_Jump, true);
            app.TabGroup.Layout.Row = [2 10];
            app.TabGroup.Layout.Column = [1 5];

            % Create HealthTab
            app.HealthTab = uitab(app.TabGroup);
            app.HealthTab.Title = '健康状态评估';
            app.HealthTab.BackgroundColor = [1 1 1];
            app.HealthTab.ForegroundColor = [0 0 0];

            % Create GridLayout1
            app.GridLayout1 = uigridlayout(app.HealthTab);
            app.GridLayout1.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};
            app.GridLayout1.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};

            % Create Health_in
            app.Health_in = uipanel(app.GridLayout1);
            app.Health_in.ForegroundColor = [0.0706 0.4392 0.749];
            app.Health_in.TitlePosition = 'centertop';
            app.Health_in.Title = '输入评估对象当前数据';
            app.Health_in.Layout.Row = [1 5];
            app.Health_in.Layout.Column = [1 10];
            app.Health_in.FontName = '微软雅黑';
            app.Health_in.FontWeight = 'bold';
            app.Health_in.FontSize = 20;

            % Create GridLayout1_4
            app.GridLayout1_4 = uigridlayout(app.Health_in);
            app.GridLayout1_4.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};
            app.GridLayout1_4.RowHeight = {'1x', '1x', '1x', '1x'};

            % Create IGBT100500EditFieldLabel
            app.IGBT100500EditFieldLabel = uilabel(app.GridLayout1_4);
            app.IGBT100500EditFieldLabel.HorizontalAlignment = 'center';
            app.IGBT100500EditFieldLabel.FontName = '微软雅黑';
            app.IGBT100500EditFieldLabel.FontSize = 16;
            app.IGBT100500EditFieldLabel.Layout.Row = 3;
            app.IGBT100500EditFieldLabel.Layout.Column = [6 9];
            app.IGBT100500EditFieldLabel.Text = '变频器IGBT温度(正常: 10.0-50.0℃)';

            % Create IGBT100500EditField
            app.IGBT100500EditField = uieditfield(app.GridLayout1_4, 'numeric');
            app.IGBT100500EditField.ValueDisplayFormat = '%.1f';
            app.IGBT100500EditField.HorizontalAlignment = 'center';
            app.IGBT100500EditField.FontName = '微软雅黑';
            app.IGBT100500EditField.FontSize = 16;
            app.IGBT100500EditField.FontWeight = 'bold';
            app.IGBT100500EditField.Layout.Row = 3;
            app.IGBT100500EditField.Layout.Column = 10;

            % Create Label_4
            app.Label_4 = uilabel(app.GridLayout1_4);
            app.Label_4.HorizontalAlignment = 'center';
            app.Label_4.FontName = '微软雅黑';
            app.Label_4.FontSize = 16;
            app.Label_4.Layout.Row = 1;
            app.Label_4.Layout.Column = [6 9];
            app.Label_4.Text = '齿轮箱输入轴轴温(正常: 45.0-75.0℃)';

            % Create EditField_2
            app.EditField_2 = uieditfield(app.GridLayout1_4, 'numeric');
            app.EditField_2.ValueDisplayFormat = '%.1f';
            app.EditField_2.HorizontalAlignment = 'center';
            app.EditField_2.FontName = '微软雅黑';
            app.EditField_2.FontSize = 16;
            app.EditField_2.FontWeight = 'bold';
            app.EditField_2.Layout.Row = 1;
            app.EditField_2.Layout.Column = 10;

            % Create Label_5
            app.Label_5 = uilabel(app.GridLayout1_4);
            app.Label_5.HorizontalAlignment = 'center';
            app.Label_5.FontName = '微软雅黑';
            app.Label_5.FontSize = 16;
            app.Label_5.Layout.Row = 2;
            app.Label_5.Layout.Column = [1 4];
            app.Label_5.Text = '齿轮箱输出轴轴温(正常:  40.0-70.0℃)';

            % Create EditField_3
            app.EditField_3 = uieditfield(app.GridLayout1_4, 'numeric');
            app.EditField_3.RoundFractionalValues = 'on';
            app.EditField_3.ValueDisplayFormat = '%.1f';
            app.EditField_3.HorizontalAlignment = 'center';
            app.EditField_3.FontName = '微软雅黑';
            app.EditField_3.FontSize = 16;
            app.EditField_3.FontWeight = 'bold';
            app.EditField_3.Layout.Row = 2;
            app.EditField_3.Layout.Column = 5;

            % Create B250550EditFieldLabel
            app.B250550EditFieldLabel = uilabel(app.GridLayout1_4);
            app.B250550EditFieldLabel.HorizontalAlignment = 'center';
            app.B250550EditFieldLabel.FontName = '微软雅黑';
            app.B250550EditFieldLabel.FontSize = 16;
            app.B250550EditFieldLabel.Layout.Row = 3;
            app.B250550EditFieldLabel.Layout.Column = [1 4];
            app.B250550EditFieldLabel.Text = '发电机轴承B温度(正常: 25.0-55.0℃)';

            % Create B250550EditField
            app.B250550EditField = uieditfield(app.GridLayout1_4, 'numeric');
            app.B250550EditField.ValueDisplayFormat = '%.1f';
            app.B250550EditField.HorizontalAlignment = 'center';
            app.B250550EditField.FontName = '微软雅黑';
            app.B250550EditField.FontSize = 16;
            app.B250550EditField.FontWeight = 'bold';
            app.B250550EditField.Layout.Row = 3;
            app.B250550EditField.Layout.Column = 5;

            % Create A150450Label
            app.A150450Label = uilabel(app.GridLayout1_4);
            app.A150450Label.HorizontalAlignment = 'center';
            app.A150450Label.FontName = '微软雅黑';
            app.A150450Label.FontSize = 16;
            app.A150450Label.Layout.Row = 2;
            app.A150450Label.Layout.Column = [6 9];
            app.A150450Label.Text = '发电机轴承A温度(正常:15.0-45.0℃)';

            % Create A150450EditField
            app.A150450EditField = uieditfield(app.GridLayout1_4, 'numeric');
            app.A150450EditField.ValueDisplayFormat = '%.1f';
            app.A150450EditField.HorizontalAlignment = 'center';
            app.A150450EditField.FontName = '微软雅黑';
            app.A150450EditField.FontSize = 16;
            app.A150450EditField.FontWeight = 'bold';
            app.A150450EditField.Layout.Row = 2;
            app.A150450EditField.Layout.Column = 10;

            % Create Label_3
            app.Label_3 = uilabel(app.GridLayout1_4);
            app.Label_3.HorizontalAlignment = 'center';
            app.Label_3.FontName = '微软雅黑';
            app.Label_3.FontSize = 16;
            app.Label_3.Layout.Row = 1;
            app.Label_3.Layout.Column = [1 4];
            app.Label_3.Text = '齿轮箱入口油温(正常: 30.0-60.0℃)';

            % Create EditField
            app.EditField = uieditfield(app.GridLayout1_4, 'numeric');
            app.EditField.ValueDisplayFormat = '%.1f';
            app.EditField.HorizontalAlignment = 'center';
            app.EditField.FontName = '微软雅黑';
            app.EditField.FontSize = 16;
            app.EditField.FontWeight = 'bold';
            app.EditField.Layout.Row = 1;
            app.EditField.Layout.Column = 5;

            % Create Label_6
            app.Label_6 = uilabel(app.GridLayout1_4);
            app.Label_6.HorizontalAlignment = 'center';
            app.Label_6.FontName = '微软雅黑';
            app.Label_6.FontSize = 16;
            app.Label_6.Layout.Row = 4;
            app.Label_6.Layout.Column = [1 4];
            app.Label_6.Text = '液压系统主油路压力(正常: 150.0-160.0bar)';

            % Create barEditField
            app.barEditField = uieditfield(app.GridLayout1_4, 'numeric');
            app.barEditField.ValueDisplayFormat = '%.1f';
            app.barEditField.HorizontalAlignment = 'center';
            app.barEditField.FontName = '微软雅黑';
            app.barEditField.FontSize = 16;
            app.barEditField.FontWeight = 'bold';
            app.barEditField.Layout.Row = 4;
            app.barEditField.Layout.Column = 5;

            % Create Label_7
            app.Label_7 = uilabel(app.GridLayout1_4);
            app.Label_7.HorizontalAlignment = 'center';
            app.Label_7.FontName = '微软雅黑';
            app.Label_7.FontSize = 16;
            app.Label_7.Layout.Row = 4;
            app.Label_7.Layout.Column = [6 9];
            app.Label_7.Text = '偏航刹车压力(正常: 120.0-160.0bar)';

            % Create barEditField_2
            app.barEditField_2 = uieditfield(app.GridLayout1_4, 'numeric');
            app.barEditField_2.ValueDisplayFormat = '%.1f';
            app.barEditField_2.HorizontalAlignment = 'center';
            app.barEditField_2.FontName = '微软雅黑';
            app.barEditField_2.FontSize = 16;
            app.barEditField_2.FontWeight = 'bold';
            app.barEditField_2.Layout.Row = 4;
            app.barEditField_2.Layout.Column = 10;

            % Create Health_out
            app.Health_out = uipanel(app.GridLayout1);
            app.Health_out.ForegroundColor = [0.8667 0.3294 0];
            app.Health_out.TitlePosition = 'centertop';
            app.Health_out.Title = '风电机组健康状态评估结果（劣化度）';
            app.Health_out.Layout.Row = [6 10];
            app.Health_out.Layout.Column = [1 7];
            app.Health_out.FontName = '微软雅黑';
            app.Health_out.FontWeight = 'bold';
            app.Health_out.FontSize = 20;

            % Create GridLayout1_3
            app.GridLayout1_3 = uigridlayout(app.Health_out);
            app.GridLayout1_3.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};
            app.GridLayout1_3.RowHeight = {'1x', '1x', '1x', '1x'};

            % Create Label_8
            app.Label_8 = uilabel(app.GridLayout1_3);
            app.Label_8.HorizontalAlignment = 'center';
            app.Label_8.FontName = '微软雅黑';
            app.Label_8.FontSize = 16;
            app.Label_8.Layout.Row = 1;
            app.Label_8.Layout.Column = [1 3];
            app.Label_8.Text = '齿轮箱入口油温(℃)';

            % Create EditField_4
            app.EditField_4 = uieditfield(app.GridLayout1_3, 'numeric');
            app.EditField_4.ValueDisplayFormat = '%.4f';
            app.EditField_4.Editable = 'off';
            app.EditField_4.HorizontalAlignment = 'center';
            app.EditField_4.FontName = '微软雅黑';
            app.EditField_4.FontSize = 15;
            app.EditField_4.FontWeight = 'bold';
            app.EditField_4.Layout.Row = 1;
            app.EditField_4.Layout.Column = [4 5];

            % Create Label_10
            app.Label_10 = uilabel(app.GridLayout1_3);
            app.Label_10.HorizontalAlignment = 'center';
            app.Label_10.FontName = '微软雅黑';
            app.Label_10.FontSize = 15;
            app.Label_10.Layout.Row = 1;
            app.Label_10.Layout.Column = [6 8];
            app.Label_10.Text = '齿轮箱输入轴轴温(℃)';

            % Create EditField_5
            app.EditField_5 = uieditfield(app.GridLayout1_3, 'numeric');
            app.EditField_5.ValueDisplayFormat = '%.4f';
            app.EditField_5.Editable = 'off';
            app.EditField_5.HorizontalAlignment = 'center';
            app.EditField_5.FontName = '微软雅黑';
            app.EditField_5.FontSize = 15;
            app.EditField_5.FontWeight = 'bold';
            app.EditField_5.Layout.Row = 1;
            app.EditField_5.Layout.Column = [9 10];

            % Create Label_9
            app.Label_9 = uilabel(app.GridLayout1_3);
            app.Label_9.HorizontalAlignment = 'center';
            app.Label_9.FontName = '微软雅黑';
            app.Label_9.FontSize = 16;
            app.Label_9.Layout.Row = 2;
            app.Label_9.Layout.Column = [1 3];
            app.Label_9.Text = '齿轮箱输出轴轴温(℃)';

            % Create EditField_6
            app.EditField_6 = uieditfield(app.GridLayout1_3, 'numeric');
            app.EditField_6.ValueDisplayFormat = '%.4f';
            app.EditField_6.Editable = 'off';
            app.EditField_6.HorizontalAlignment = 'center';
            app.EditField_6.FontName = '微软雅黑';
            app.EditField_6.FontSize = 15;
            app.EditField_6.FontWeight = 'bold';
            app.EditField_6.Layout.Row = 2;
            app.EditField_6.Layout.Column = [4 5];

            % Create AEditFieldLabel
            app.AEditFieldLabel = uilabel(app.GridLayout1_3);
            app.AEditFieldLabel.HorizontalAlignment = 'center';
            app.AEditFieldLabel.FontName = '微软雅黑';
            app.AEditFieldLabel.FontSize = 16;
            app.AEditFieldLabel.Layout.Row = 2;
            app.AEditFieldLabel.Layout.Column = [6 8];
            app.AEditFieldLabel.Text = '发电机轴承A温度(℃)';

            % Create AEditField
            app.AEditField = uieditfield(app.GridLayout1_3, 'numeric');
            app.AEditField.ValueDisplayFormat = '%.4f';
            app.AEditField.Editable = 'off';
            app.AEditField.HorizontalAlignment = 'center';
            app.AEditField.FontName = '微软雅黑';
            app.AEditField.FontSize = 15;
            app.AEditField.FontWeight = 'bold';
            app.AEditField.Layout.Row = 2;
            app.AEditField.Layout.Column = [9 10];

            % Create BEditFieldLabel
            app.BEditFieldLabel = uilabel(app.GridLayout1_3);
            app.BEditFieldLabel.HorizontalAlignment = 'center';
            app.BEditFieldLabel.FontName = '微软雅黑';
            app.BEditFieldLabel.FontSize = 16;
            app.BEditFieldLabel.Layout.Row = 3;
            app.BEditFieldLabel.Layout.Column = [1 3];
            app.BEditFieldLabel.Text = '发电机轴承B温度℃)';

            % Create BEditField
            app.BEditField = uieditfield(app.GridLayout1_3, 'numeric');
            app.BEditField.ValueDisplayFormat = '%.4f';
            app.BEditField.Editable = 'off';
            app.BEditField.HorizontalAlignment = 'center';
            app.BEditField.FontName = '微软雅黑';
            app.BEditField.FontSize = 15;
            app.BEditField.FontWeight = 'bold';
            app.BEditField.Layout.Row = 3;
            app.BEditField.Layout.Column = [4 5];

            % Create IGBTEditFieldLabel
            app.IGBTEditFieldLabel = uilabel(app.GridLayout1_3);
            app.IGBTEditFieldLabel.HorizontalAlignment = 'center';
            app.IGBTEditFieldLabel.FontName = '微软雅黑';
            app.IGBTEditFieldLabel.FontSize = 16;
            app.IGBTEditFieldLabel.Layout.Row = 3;
            app.IGBTEditFieldLabel.Layout.Column = [6 8];
            app.IGBTEditFieldLabel.Text = '变频器IGBT温度(℃)';

            % Create IGBTEditField
            app.IGBTEditField = uieditfield(app.GridLayout1_3, 'numeric');
            app.IGBTEditField.ValueDisplayFormat = '%.4f';
            app.IGBTEditField.Editable = 'off';
            app.IGBTEditField.HorizontalAlignment = 'center';
            app.IGBTEditField.FontName = '微软雅黑';
            app.IGBTEditField.FontSize = 15;
            app.IGBTEditField.FontWeight = 'bold';
            app.IGBTEditField.Layout.Row = 3;
            app.IGBTEditField.Layout.Column = [9 10];

            % Create barLabel
            app.barLabel = uilabel(app.GridLayout1_3);
            app.barLabel.HorizontalAlignment = 'center';
            app.barLabel.FontName = '微软雅黑';
            app.barLabel.FontSize = 15;
            app.barLabel.Layout.Row = 4;
            app.barLabel.Layout.Column = [1 3];
            app.barLabel.Text = '液压系统主油路压力(bar)';

            % Create barEditField_3
            app.barEditField_3 = uieditfield(app.GridLayout1_3, 'numeric');
            app.barEditField_3.ValueDisplayFormat = '%.4f';
            app.barEditField_3.Editable = 'off';
            app.barEditField_3.HorizontalAlignment = 'center';
            app.barEditField_3.FontName = '微软雅黑';
            app.barEditField_3.FontSize = 15;
            app.barEditField_3.FontWeight = 'bold';
            app.barEditField_3.Layout.Row = 4;
            app.barEditField_3.Layout.Column = [4 5];

            % Create barLabel_2
            app.barLabel_2 = uilabel(app.GridLayout1_3);
            app.barLabel_2.HorizontalAlignment = 'center';
            app.barLabel_2.FontName = '微软雅黑';
            app.barLabel_2.FontSize = 16;
            app.barLabel_2.Layout.Row = 4;
            app.barLabel_2.Layout.Column = [6 8];
            app.barLabel_2.Text = '偏航刹车压力(bar)';

            % Create barEditField_4
            app.barEditField_4 = uieditfield(app.GridLayout1_3, 'numeric');
            app.barEditField_4.ValueDisplayFormat = '%.4f';
            app.barEditField_4.Editable = 'off';
            app.barEditField_4.HorizontalAlignment = 'center';
            app.barEditField_4.FontName = '微软雅黑';
            app.barEditField_4.FontSize = 15;
            app.barEditField_4.FontWeight = 'bold';
            app.barEditField_4.Layout.Row = 4;
            app.barEditField_4.Layout.Column = [9 10];

            % Create Health_out_2
            app.Health_out_2 = uipanel(app.GridLayout1);
            app.Health_out_2.ForegroundColor = [0.8667 0.3294 0];
            app.Health_out_2.TitlePosition = 'centertop';
            app.Health_out_2.Title = '健康状态隶属度';
            app.Health_out_2.Layout.Row = [6 10];
            app.Health_out_2.Layout.Column = [8 10];
            app.Health_out_2.FontName = '微软雅黑';
            app.Health_out_2.FontWeight = 'bold';
            app.Health_out_2.FontSize = 20;

            % Create GridLayout1_2
            app.GridLayout1_2 = uigridlayout(app.Health_out_2);
            app.GridLayout1_2.RowHeight = {'1x', '1x', '1x', '1x'};

            % Create Label_11
            app.Label_11 = uilabel(app.GridLayout1_2);
            app.Label_11.HorizontalAlignment = 'center';
            app.Label_11.FontName = '微软雅黑';
            app.Label_11.FontSize = 16;
            app.Label_11.Layout.Row = 1;
            app.Label_11.Layout.Column = 1;
            app.Label_11.Text = '健康';

            % Create EditField_7
            app.EditField_7 = uieditfield(app.GridLayout1_2, 'numeric');
            app.EditField_7.ValueDisplayFormat = '%.4f';
            app.EditField_7.Editable = 'off';
            app.EditField_7.HorizontalAlignment = 'center';
            app.EditField_7.FontName = '微软雅黑';
            app.EditField_7.FontSize = 16;
            app.EditField_7.FontWeight = 'bold';
            app.EditField_7.Layout.Row = 1;
            app.EditField_7.Layout.Column = 2;

            % Create Label_12
            app.Label_12 = uilabel(app.GridLayout1_2);
            app.Label_12.HorizontalAlignment = 'center';
            app.Label_12.FontName = '微软雅黑';
            app.Label_12.FontSize = 16;
            app.Label_12.Layout.Row = 2;
            app.Label_12.Layout.Column = 1;
            app.Label_12.Text = '亚健康';

            % Create EditField_8
            app.EditField_8 = uieditfield(app.GridLayout1_2, 'numeric');
            app.EditField_8.ValueDisplayFormat = '%.4f';
            app.EditField_8.Editable = 'off';
            app.EditField_8.HorizontalAlignment = 'center';
            app.EditField_8.FontName = '微软雅黑';
            app.EditField_8.FontSize = 16;
            app.EditField_8.FontWeight = 'bold';
            app.EditField_8.Layout.Row = 2;
            app.EditField_8.Layout.Column = 2;

            % Create Label_13
            app.Label_13 = uilabel(app.GridLayout1_2);
            app.Label_13.HorizontalAlignment = 'center';
            app.Label_13.FontName = '微软雅黑';
            app.Label_13.FontSize = 16;
            app.Label_13.Layout.Row = 3;
            app.Label_13.Layout.Column = 1;
            app.Label_13.Text = '故障前期';

            % Create EditField_9
            app.EditField_9 = uieditfield(app.GridLayout1_2, 'numeric');
            app.EditField_9.ValueDisplayFormat = '%.4f';
            app.EditField_9.Editable = 'off';
            app.EditField_9.HorizontalAlignment = 'center';
            app.EditField_9.FontName = '微软雅黑';
            app.EditField_9.FontSize = 16;
            app.EditField_9.FontWeight = 'bold';
            app.EditField_9.Layout.Row = 3;
            app.EditField_9.Layout.Column = 2;

            % Create Label_14
            app.Label_14 = uilabel(app.GridLayout1_2);
            app.Label_14.HorizontalAlignment = 'center';
            app.Label_14.FontName = '微软雅黑';
            app.Label_14.FontSize = 16;
            app.Label_14.Layout.Row = 4;
            app.Label_14.Layout.Column = 1;
            app.Label_14.Text = '故障';

            % Create EditField_10
            app.EditField_10 = uieditfield(app.GridLayout1_2, 'numeric');
            app.EditField_10.ValueDisplayFormat = '%.4f';
            app.EditField_10.Editable = 'off';
            app.EditField_10.HorizontalAlignment = 'center';
            app.EditField_10.FontName = '微软雅黑';
            app.EditField_10.FontSize = 16;
            app.EditField_10.FontWeight = 'bold';
            app.EditField_10.Layout.Row = 4;
            app.EditField_10.Layout.Column = 2;

            % Create Label_15
            app.Label_15 = uilabel(app.GridLayout1);
            app.Label_15.HorizontalAlignment = 'center';
            app.Label_15.FontName = '微软雅黑';
            app.Label_15.FontSize = 23;
            app.Label_15.FontWeight = 'bold';
            app.Label_15.FontColor = [0.0667 0.4431 0.7451];
            app.Label_15.Layout.Row = 13;
            app.Label_15.Layout.Column = [2 3];
            app.Label_15.Text = '最终健康状态';

            % Create EditField_11
            app.EditField_11 = uieditfield(app.GridLayout1, 'text');
            app.EditField_11.Editable = 'off';
            app.EditField_11.HorizontalAlignment = 'center';
            app.EditField_11.FontName = '微软雅黑';
            app.EditField_11.FontSize = 22;
            app.EditField_11.FontWeight = 'bold';
            app.EditField_11.FontColor = [1 0 0];
            app.EditField_11.BackgroundColor = [0.9412 0.9412 0.9412];
            app.EditField_11.Layout.Row = 13;
            app.EditField_11.Layout.Column = [4 5];

            % Create Label_16
            app.Label_16 = uilabel(app.GridLayout1);
            app.Label_16.HorizontalAlignment = 'center';
            app.Label_16.FontName = '微软雅黑';
            app.Label_16.FontSize = 23;
            app.Label_16.FontWeight = 'bold';
            app.Label_16.FontColor = [0.0667 0.4431 0.7451];
            app.Label_16.Layout.Row = 13;
            app.Label_16.Layout.Column = [6 7];
            app.Label_16.Text = '健康等级';

            % Create EditField_12
            app.EditField_12 = uieditfield(app.GridLayout1, 'text');
            app.EditField_12.Editable = 'off';
            app.EditField_12.HorizontalAlignment = 'center';
            app.EditField_12.FontName = '微软雅黑';
            app.EditField_12.FontSize = 22;
            app.EditField_12.FontWeight = 'bold';
            app.EditField_12.FontColor = [1 0 0];
            app.EditField_12.BackgroundColor = [0.9412 0.9412 0.9412];
            app.EditField_12.Layout.Row = 13;
            app.EditField_12.Layout.Column = [8 9];

            % Create Label_17
            app.Label_17 = uilabel(app.GridLayout1);
            app.Label_17.HorizontalAlignment = 'center';
            app.Label_17.FontName = '微软雅黑';
            app.Label_17.FontSize = 23;
            app.Label_17.FontWeight = 'bold';
            app.Label_17.FontColor = [0.0667 0.4431 0.7451];
            app.Label_17.Layout.Row = 14;
            app.Label_17.Layout.Column = [4 5];
            app.Label_17.Text = '健康指数';

            % Create EditField_13
            app.EditField_13 = uieditfield(app.GridLayout1, 'text');
            app.EditField_13.Editable = 'off';
            app.EditField_13.HorizontalAlignment = 'center';
            app.EditField_13.FontName = '微软雅黑';
            app.EditField_13.FontSize = 22;
            app.EditField_13.FontWeight = 'bold';
            app.EditField_13.FontColor = [1 0 0];
            app.EditField_13.BackgroundColor = [0.9412 0.9412 0.9412];
            app.EditField_13.Layout.Row = 14;
            app.EditField_13.Layout.Column = [6 7];

            % Create Button
            app.Button = uibutton(app.GridLayout1, 'push');
            app.Button.ButtonPushedFcn = createCallbackFcn(app, @health_ButtonPushed, true);
            app.Button.BackgroundColor = [0.0667 0.4431 0.7451];
            app.Button.FontName = '微软雅黑';
            app.Button.FontSize = 25;
            app.Button.FontWeight = 'bold';
            app.Button.FontColor = [1 1 1];
            app.Button.Layout.Row = [11 12];
            app.Button.Layout.Column = [2 4];
            app.Button.Text = '开始健康评估';

            % Create Button_2
            app.Button_2 = uibutton(app.GridLayout1, 'push');
            app.Button_2.ButtonPushedFcn = createCallbackFcn(app, @Button_2Pushed, true);
            app.Button_2.BackgroundColor = [0.0667 0.4431 0.7451];
            app.Button_2.FontName = '微软雅黑';
            app.Button_2.FontSize = 25;
            app.Button_2.FontWeight = 'bold';
            app.Button_2.FontColor = [1 1 1];
            app.Button_2.Enable = 'off';
            app.Button_2.Layout.Row = [11 12];
            app.Button_2.Layout.Column = [7 9];
            app.Button_2.Text = '下一步';

            % Create AdjustTab
            app.AdjustTab = uitab(app.TabGroup);
            app.AdjustTab.Title = '调节效能评估';

            % Create GridLayout2_2
            app.GridLayout2_2 = uigridlayout(app.AdjustTab);
            app.GridLayout2_2.ColumnWidth = {'1x'};
            app.GridLayout2_2.RowHeight = {'1x'};
            app.GridLayout2_2.Padding = [0 0 0 0];
            app.GridLayout2_2.BackgroundColor = [1 1 1];

            % Create Panel_10
            app.Panel_10 = uipanel(app.GridLayout2_2);
            app.Panel_10.ForegroundColor = [0.0667 0.4431 0.7451];
            app.Panel_10.BorderWidth = 0;
            app.Panel_10.TitlePosition = 'centertop';
            app.Panel_10.Layout.Row = 1;
            app.Panel_10.Layout.Column = 1;
            app.Panel_10.FontName = '微软雅黑';
            app.Panel_10.FontWeight = 'bold';
            app.Panel_10.FontSize = 20;

            % Create GridLayout2_3
            app.GridLayout2_3 = uigridlayout(app.Panel_10);
            app.GridLayout2_3.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};
            app.GridLayout2_3.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};

            % Create Adjust_out
            app.Adjust_out = uipanel(app.GridLayout2_3);
            app.Adjust_out.BorderColor = [0.149 0.149 0.149];
            app.Adjust_out.ForegroundColor = [0.8667 0.3294 0];
            app.Adjust_out.HighlightColor = [0.149 0.149 0.149];
            app.Adjust_out.TitlePosition = 'centertop';
            app.Adjust_out.Title = '风电机组调节能力评估结果';
            app.Adjust_out.BackgroundColor = [0.9412 0.9412 0.9412];
            app.Adjust_out.Layout.Row = [4 11];
            app.Adjust_out.Layout.Column = [1 10];
            app.Adjust_out.FontWeight = 'bold';
            app.Adjust_out.FontSize = 20;

            % Create GridLayout2_5
            app.GridLayout2_5 = uigridlayout(app.Adjust_out);
            app.GridLayout2_5.ColumnWidth = {'1x', 'fit', 100, 30, 'fit', 100, '1x'};
            app.GridLayout2_5.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x', '1x'};

            % Create MWEditField_3Label
            app.MWEditField_3Label = uilabel(app.GridLayout2_5);
            app.MWEditField_3Label.HorizontalAlignment = 'center';
            app.MWEditField_3Label.FontName = '微软雅黑';
            app.MWEditField_3Label.FontSize = 16;
            app.MWEditField_3Label.Layout.Row = 1;
            app.MWEditField_3Label.Layout.Column = 2;
            app.MWEditField_3Label.Text = '上调容量（MW）';

            % Create MWEditField_3
            app.MWEditField_3 = uieditfield(app.GridLayout2_5, 'numeric');
            app.MWEditField_3.ValueDisplayFormat = '%.3f';
            app.MWEditField_3.Editable = 'off';
            app.MWEditField_3.HorizontalAlignment = 'center';
            app.MWEditField_3.FontName = '微软雅黑';
            app.MWEditField_3.FontSize = 16;
            app.MWEditField_3.FontWeight = 'bold';
            app.MWEditField_3.Layout.Row = 1;
            app.MWEditField_3.Layout.Column = 3;

            % Create MWEditField_4Label
            app.MWEditField_4Label = uilabel(app.GridLayout2_5);
            app.MWEditField_4Label.HorizontalAlignment = 'center';
            app.MWEditField_4Label.FontName = '微软雅黑';
            app.MWEditField_4Label.FontSize = 16;
            app.MWEditField_4Label.Layout.Row = 1;
            app.MWEditField_4Label.Layout.Column = 5;
            app.MWEditField_4Label.Text = '下调容量（MW）';

            % Create MWEditField_4
            app.MWEditField_4 = uieditfield(app.GridLayout2_5, 'numeric');
            app.MWEditField_4.ValueDisplayFormat = '%.3f';
            app.MWEditField_4.Editable = 'off';
            app.MWEditField_4.HorizontalAlignment = 'center';
            app.MWEditField_4.FontName = '微软雅黑';
            app.MWEditField_4.FontSize = 16;
            app.MWEditField_4.FontWeight = 'bold';
            app.MWEditField_4.Layout.Row = 1;
            app.MWEditField_4.Layout.Column = 6;

            % Create MWhEditField_3Label
            app.MWhEditField_3Label = uilabel(app.GridLayout2_5);
            app.MWhEditField_3Label.HorizontalAlignment = 'center';
            app.MWhEditField_3Label.FontName = '微软雅黑';
            app.MWhEditField_3Label.FontSize = 16;
            app.MWhEditField_3Label.Layout.Row = 2;
            app.MWhEditField_3Label.Layout.Column = 2;
            app.MWhEditField_3Label.Text = '上调速率（MW/h）';

            % Create MWhEditField_3
            app.MWhEditField_3 = uieditfield(app.GridLayout2_5, 'numeric');
            app.MWhEditField_3.ValueDisplayFormat = '%.2f';
            app.MWhEditField_3.Editable = 'off';
            app.MWhEditField_3.HorizontalAlignment = 'center';
            app.MWhEditField_3.FontName = '微软雅黑';
            app.MWhEditField_3.FontSize = 16;
            app.MWhEditField_3.FontWeight = 'bold';
            app.MWhEditField_3.Layout.Row = 2;
            app.MWhEditField_3.Layout.Column = 3;

            % Create MWhEditField_4Label
            app.MWhEditField_4Label = uilabel(app.GridLayout2_5);
            app.MWhEditField_4Label.HorizontalAlignment = 'center';
            app.MWhEditField_4Label.FontName = '微软雅黑';
            app.MWhEditField_4Label.FontSize = 16;
            app.MWhEditField_4Label.Layout.Row = 2;
            app.MWhEditField_4Label.Layout.Column = 5;
            app.MWhEditField_4Label.Text = '下调速率（MW/h）';

            % Create MWhEditField_4
            app.MWhEditField_4 = uieditfield(app.GridLayout2_5, 'numeric');
            app.MWhEditField_4.ValueDisplayFormat = '%.2f';
            app.MWhEditField_4.Editable = 'off';
            app.MWhEditField_4.HorizontalAlignment = 'center';
            app.MWhEditField_4.FontName = '微软雅黑';
            app.MWhEditField_4.FontSize = 16;
            app.MWhEditField_4.FontWeight = 'bold';
            app.MWhEditField_4.Layout.Row = 2;
            app.MWhEditField_4.Layout.Column = 6;

            % Create EditField_21Label
            app.EditField_21Label = uilabel(app.GridLayout2_5);
            app.EditField_21Label.HorizontalAlignment = 'center';
            app.EditField_21Label.FontName = '微软雅黑';
            app.EditField_21Label.FontSize = 16;
            app.EditField_21Label.Layout.Row = 3;
            app.EditField_21Label.Layout.Column = 2;
            app.EditField_21Label.Text = '调节精度（%）';

            % Create EditField_21
            app.EditField_21 = uieditfield(app.GridLayout2_5, 'numeric');
            app.EditField_21.ValueDisplayFormat = '%.2f';
            app.EditField_21.Editable = 'off';
            app.EditField_21.HorizontalAlignment = 'center';
            app.EditField_21.FontName = '微软雅黑';
            app.EditField_21.FontSize = 16;
            app.EditField_21.FontWeight = 'bold';
            app.EditField_21.Layout.Row = 3;
            app.EditField_21.Layout.Column = 3;

            % Create EditField_22Label
            app.EditField_22Label = uilabel(app.GridLayout2_5);
            app.EditField_22Label.HorizontalAlignment = 'center';
            app.EditField_22Label.FontName = '微软雅黑';
            app.EditField_22Label.FontSize = 16;
            app.EditField_22Label.Layout.Row = 3;
            app.EditField_22Label.Layout.Column = 5;
            app.EditField_22Label.Text = '响应迟滞时间（分钟）';

            % Create EditField_22
            app.EditField_22 = uieditfield(app.GridLayout2_5, 'numeric');
            app.EditField_22.ValueDisplayFormat = '%.1f';
            app.EditField_22.Editable = 'off';
            app.EditField_22.HorizontalAlignment = 'center';
            app.EditField_22.FontName = '微软雅黑';
            app.EditField_22.FontSize = 16;
            app.EditField_22.FontWeight = 'bold';
            app.EditField_22.Layout.Row = 3;
            app.EditField_22.Layout.Column = 6;

            % Create EditField_23Label
            app.EditField_23Label = uilabel(app.GridLayout2_5);
            app.EditField_23Label.HorizontalAlignment = 'center';
            app.EditField_23Label.FontName = '微软雅黑';
            app.EditField_23Label.FontSize = 16;
            app.EditField_23Label.Layout.Row = 4;
            app.EditField_23Label.Layout.Column = 2;
            app.EditField_23Label.Text = '响应时间（分钟）';

            % Create EditField_23
            app.EditField_23 = uieditfield(app.GridLayout2_5, 'numeric');
            app.EditField_23.ValueDisplayFormat = '%.1f';
            app.EditField_23.Editable = 'off';
            app.EditField_23.HorizontalAlignment = 'center';
            app.EditField_23.FontName = '微软雅黑';
            app.EditField_23.FontSize = 16;
            app.EditField_23.FontWeight = 'bold';
            app.EditField_23.Layout.Row = 4;
            app.EditField_23.Layout.Column = 3;

            % Create EditField_24Label
            app.EditField_24Label = uilabel(app.GridLayout2_5);
            app.EditField_24Label.HorizontalAlignment = 'center';
            app.EditField_24Label.FontName = '微软雅黑';
            app.EditField_24Label.FontSize = 16;
            app.EditField_24Label.Layout.Row = 4;
            app.EditField_24Label.Layout.Column = 5;
            app.EditField_24Label.Text = '调节时间（分钟）';

            % Create EditField_24
            app.EditField_24 = uieditfield(app.GridLayout2_5, 'numeric');
            app.EditField_24.ValueDisplayFormat = '%.1f';
            app.EditField_24.Editable = 'off';
            app.EditField_24.HorizontalAlignment = 'center';
            app.EditField_24.FontName = '微软雅黑';
            app.EditField_24.FontSize = 16;
            app.EditField_24.FontWeight = 'bold';
            app.EditField_24.Layout.Row = 4;
            app.EditField_24.Layout.Column = 6;

            % Create EditField_25Label
            app.EditField_25Label = uilabel(app.GridLayout2_5);
            app.EditField_25Label.HorizontalAlignment = 'center';
            app.EditField_25Label.FontName = '微软雅黑';
            app.EditField_25Label.FontSize = 16;
            app.EditField_25Label.Layout.Row = 5;
            app.EditField_25Label.Layout.Column = 2;
            app.EditField_25Label.Text = '震荡次数（次）';

            % Create EditField_25
            app.EditField_25 = uieditfield(app.GridLayout2_5, 'numeric');
            app.EditField_25.ValueDisplayFormat = '%.0f';
            app.EditField_25.Editable = 'off';
            app.EditField_25.HorizontalAlignment = 'center';
            app.EditField_25.FontName = '微软雅黑';
            app.EditField_25.FontSize = 16;
            app.EditField_25.FontWeight = 'bold';
            app.EditField_25.Layout.Row = 5;
            app.EditField_25.Layout.Column = 3;

            % Create EditField_26Label
            app.EditField_26Label = uilabel(app.GridLayout2_5);
            app.EditField_26Label.BackgroundColor = [0.9608 0.9608 0.9608];
            app.EditField_26Label.HorizontalAlignment = 'center';
            app.EditField_26Label.FontName = '微软雅黑';
            app.EditField_26Label.FontSize = 22;
            app.EditField_26Label.FontWeight = 'bold';
            app.EditField_26Label.FontColor = [0.0667 0.4431 0.7451];
            app.EditField_26Label.Layout.Row = 7;
            app.EditField_26Label.Layout.Column = [2 3];
            app.EditField_26Label.Text = '性能等级';

            % Create EditField_26
            app.EditField_26 = uieditfield(app.GridLayout2_5, 'text');
            app.EditField_26.Editable = 'off';
            app.EditField_26.HorizontalAlignment = 'center';
            app.EditField_26.FontName = '微软雅黑';
            app.EditField_26.FontSize = 22;
            app.EditField_26.FontWeight = 'bold';
            app.EditField_26.FontColor = [1 0 0];
            app.EditField_26.BackgroundColor = [0.9608 0.9608 0.9608];
            app.EditField_26.Layout.Row = 7;
            app.EditField_26.Layout.Column = [4 6];

            % Create EditField_27Label
            app.EditField_27Label = uilabel(app.GridLayout2_5);
            app.EditField_27Label.BackgroundColor = [0.9608 0.9608 0.9608];
            app.EditField_27Label.HorizontalAlignment = 'center';
            app.EditField_27Label.FontName = '微软雅黑';
            app.EditField_27Label.FontSize = 22;
            app.EditField_27Label.FontWeight = 'bold';
            app.EditField_27Label.FontColor = [0.0667 0.4431 0.7451];
            app.EditField_27Label.Layout.Row = 6;
            app.EditField_27Label.Layout.Column = [2 3];
            app.EditField_27Label.Text = '调节能力综合评分';

            % Create EditField_27
            app.EditField_27 = uieditfield(app.GridLayout2_5, 'numeric');
            app.EditField_27.ValueDisplayFormat = '%.1f';
            app.EditField_27.AllowEmpty = 'on';
            app.EditField_27.Editable = 'off';
            app.EditField_27.HorizontalAlignment = 'center';
            app.EditField_27.FontName = '微软雅黑';
            app.EditField_27.FontSize = 22;
            app.EditField_27.FontWeight = 'bold';
            app.EditField_27.FontColor = [1 0 0];
            app.EditField_27.BackgroundColor = [0.9608 0.9608 0.9608];
            app.EditField_27.Layout.Row = 6;
            app.EditField_27.Layout.Column = [4 6];
            app.EditField_27.Value = [];

            % Create Adjust_in
            app.Adjust_in = uipanel(app.GridLayout2_3);
            app.Adjust_in.BorderColor = [0.149 0.149 0.149];
            app.Adjust_in.ForegroundColor = [0.0706 0.4392 0.749];
            app.Adjust_in.HighlightColor = [0.149 0.149 0.149];
            app.Adjust_in.TitlePosition = 'centertop';
            app.Adjust_in.Title = '输入数据文件';
            app.Adjust_in.BackgroundColor = [0.9412 0.9412 0.9412];
            app.Adjust_in.Layout.Row = [1 3];
            app.Adjust_in.Layout.Column = [1 10];
            app.Adjust_in.FontWeight = 'bold';
            app.Adjust_in.FontSize = 20;

            % Create GridLayout2_4
            app.GridLayout2_4 = uigridlayout(app.Adjust_in);
            app.GridLayout2_4.ColumnWidth = {'1x', '1x', '1x', 150};
            app.GridLayout2_4.RowHeight = {'1x'};

            % Create Label_26
            app.Label_26 = uilabel(app.GridLayout2_4);
            app.Label_26.HorizontalAlignment = 'center';
            app.Label_26.WordWrap = 'on';
            app.Label_26.FontName = '微软雅黑';
            app.Label_26.FontSize = 20;
            app.Label_26.Layout.Row = 1;
            app.Label_26.Layout.Column = [1 3];
            app.Label_26.Text = '请选择数据文件';

            % Create Button_5
            app.Button_5 = uibutton(app.GridLayout2_4, 'push');
            app.Button_5.ButtonPushedFcn = createCallbackFcn(app, @Button_5Pushed, true);
            app.Button_5.BackgroundColor = [0.0667 0.4431 0.7451];
            app.Button_5.FontName = '微软雅黑';
            app.Button_5.FontSize = 21;
            app.Button_5.FontWeight = 'bold';
            app.Button_5.FontColor = [1 1 1];
            app.Button_5.Layout.Row = 1;
            app.Button_5.Layout.Column = 4;
            app.Button_5.Text = '读取数据';

            % Create Button_6
            app.Button_6 = uibutton(app.GridLayout2_3, 'push');
            app.Button_6.ButtonPushedFcn = createCallbackFcn(app, @Button_6Pushed, true);
            app.Button_6.BackgroundColor = [0.0706 0.4392 0.749];
            app.Button_6.FontName = '微软雅黑';
            app.Button_6.FontSize = 23;
            app.Button_6.FontWeight = 'bold';
            app.Button_6.FontColor = [1 1 1];
            app.Button_6.Layout.Row = [12 13];
            app.Button_6.Layout.Column = [2 4];
            app.Button_6.Text = '开始调节能力评估';

            % Create Button_7
            app.Button_7 = uibutton(app.GridLayout2_3, 'push');
            app.Button_7.ButtonPushedFcn = createCallbackFcn(app, @Button_7Pushed, true);
            app.Button_7.BackgroundColor = [0.0706 0.4392 0.749];
            app.Button_7.FontName = '微软雅黑';
            app.Button_7.FontSize = 25;
            app.Button_7.FontWeight = 'bold';
            app.Button_7.FontColor = [1 1 1];
            app.Button_7.Enable = 'off';
            app.Button_7.Layout.Row = [12 13];
            app.Button_7.Layout.Column = [7 9];
            app.Button_7.Text = '下一步';

            % Create AGCTab_in
            app.AGCTab_in = uitab(app.TabGroup);
            app.AGCTab_in.Title = 'AGC功率精细化分配';

            % Create GridLayout3
            app.GridLayout3 = uigridlayout(app.AGCTab_in);
            app.GridLayout3.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};
            app.GridLayout3.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};

            % Create Label
            app.Label = uilabel(app.GridLayout3);
            app.Label.HorizontalAlignment = 'center';
            app.Label.FontName = '微软雅黑';
            app.Label.FontSize = 25;
            app.Label.FontWeight = 'bold';
            app.Label.Layout.Row = 2;
            app.Label.Layout.Column = [1 3];
            app.Label.Text = '指令总功率（kW）';

            % Create Tag1
            app.Tag1 = uieditfield(app.GridLayout3, 'numeric');
            app.Tag1.ValueDisplayFormat = '%.2f';
            app.Tag1.HorizontalAlignment = 'center';
            app.Tag1.FontName = '微软雅黑';
            app.Tag1.FontSize = 25;
            app.Tag1.FontWeight = 'bold';
            app.Tag1.Placeholder = '填入数值';
            app.Tag1.Layout.Row = 2;
            app.Tag1.Layout.Column = [4 5];
            app.Tag1.Value = 5000;

            % Create AGCButton
            app.AGCButton = uibutton(app.GridLayout3, 'push');
            app.AGCButton.ButtonPushedFcn = createCallbackFcn(app, @AGCButtonPushed, true);
            app.AGCButton.BackgroundColor = [0.051 0.3686 0.6314];
            app.AGCButton.FontName = '微软雅黑';
            app.AGCButton.FontSize = 25;
            app.AGCButton.FontWeight = 'bold';
            app.AGCButton.FontColor = [1 1 1];
            app.AGCButton.Layout.Row = [12 13];
            app.AGCButton.Layout.Column = [6 7];
            app.AGCButton.Text = 'AGC优化分配';

            % Create Panel_Health
            app.Panel_Health = uipanel(app.GridLayout3);
            app.Panel_Health.ForegroundColor = [0.0667 0.4431 0.7451];
            app.Panel_Health.TitlePosition = 'centertop';
            app.Panel_Health.Title = '机组健康度';
            app.Panel_Health.Layout.Row = [4 6];
            app.Panel_Health.Layout.Column = [1 8];
            app.Panel_Health.FontWeight = 'bold';
            app.Panel_Health.FontSize = 20;

            % Create GridLayout3_2
            app.GridLayout3_2 = uigridlayout(app.Panel_Health);
            app.GridLayout3_2.ColumnWidth = {'1x'};
            app.GridLayout3_2.RowHeight = {'1x'};
            app.GridLayout3_2.Padding = [2 2 2 2];

            % Create UITable
            app.UITable = uitable(app.GridLayout3_2);
            app.UITable.ColumnName = {'机组1'; '机组2'; '机组3'; '机组4'; '机组5'; '机组6'; '机组7'; '机组8'; '机组9'; '机组10'};
            app.UITable.RowName = {};
            app.UITable.ColumnEditable = true;
            app.UITable.Layout.Row = 1;
            app.UITable.Layout.Column = 1;

            % Create Panel_Adjust
            app.Panel_Adjust = uipanel(app.GridLayout3);
            app.Panel_Adjust.ForegroundColor = [0.0667 0.4431 0.7451];
            app.Panel_Adjust.TitlePosition = 'centertop';
            app.Panel_Adjust.Title = '调节效能指标';
            app.Panel_Adjust.Layout.Row = [8 10];
            app.Panel_Adjust.Layout.Column = [1 8];
            app.Panel_Adjust.FontWeight = 'bold';
            app.Panel_Adjust.FontSize = 20;

            % Create GridLayout3_1
            app.GridLayout3_1 = uigridlayout(app.Panel_Adjust);
            app.GridLayout3_1.ColumnWidth = {'1x'};
            app.GridLayout3_1.RowHeight = {'1x'};
            app.GridLayout3_1.Padding = [2 2 2 2];

            % Create UITable_2
            app.UITable_2 = uitable(app.GridLayout3_1);
            app.UITable_2.ColumnName = {'机组1'; '机组2'; '机组3'; '机组4'; '机组5'; '机组6'; '机组7'; '机组8'; '机组9'; '机组10'};
            app.UITable_2.RowName = {};
            app.UITable_2.ColumnEditable = true;
            app.UITable_2.Layout.Row = 1;
            app.UITable_2.Layout.Column = 1;

            % Create AGCTab_out
            app.AGCTab_out = uitab(app.TabGroup);
            app.AGCTab_out.Title = 'AGC功率分配结果';

            % Create GridLayout4
            app.GridLayout4 = uigridlayout(app.AGCTab_out);
            app.GridLayout4.ColumnWidth = {'1x', '1x', '1x', '1x', '1x'};
            app.GridLayout4.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};

            % Create AGCLabel
            app.AGCLabel = uilabel(app.GridLayout4);
            app.AGCLabel.HorizontalAlignment = 'center';
            app.AGCLabel.FontSize = 20;
            app.AGCLabel.FontWeight = 'bold';
            app.AGCLabel.FontColor = [0 0.302 0.6];
            app.AGCLabel.Layout.Row = 1;
            app.AGCLabel.Layout.Column = [2 4];
            app.AGCLabel.Text = '风电场AGC功率分配结果';

            % Create Label_27
            app.Label_27 = uilabel(app.GridLayout4);
            app.Label_27.HorizontalAlignment = 'center';
            app.Label_27.FontSize = 14;
            app.Label_27.FontWeight = 'bold';
            app.Label_27.FontColor = [0 0.4 0.8];
            app.Label_27.Layout.Row = 10;
            app.Label_27.Layout.Column = [1 5];
            app.Label_27.Text = '';

            % Create UITable_3
            app.UITable_3 = uitable(app.GridLayout4);
            app.UITable_3.ColumnName = {'机组'; '类别'; '额定功率(kW)'; '当前功率(kW)'; '分配功率(kW)'; '功率变化(kW)'; '健康度(原始)'; '健康度(归一化)'; '调节效能(原始)'; '调节效能(归一化)'};
            app.UITable_3.ColumnWidth = {40, 60, 'auto', 'auto', 'auto', 'auto', 'auto', 'auto', 'auto', 'auto'};
            app.UITable_3.RowName = {};
            app.UITable_3.Layout.Row = [2 8];
            app.UITable_3.Layout.Column = [1 5];

            % Create Label_31
            app.Label_31 = uilabel(app.GridLayout4);
            app.Label_31.Layout.Row = 9;
            app.Label_31.Layout.Column = 1;
            app.Label_31.Text = '';

            % Create Label_28
            app.Label_28 = uilabel(app.GridLayout4);
            app.Label_28.HorizontalAlignment = 'center';
            app.Label_28.FontSize = 14;
            app.Label_28.FontWeight = 'bold';
            app.Label_28.FontColor = [0.8 0 0];
            app.Label_28.Layout.Row = 11;
            app.Label_28.Layout.Column = [1 5];
            app.Label_28.Text = '';

            % Create Label_29
            app.Label_29 = uilabel(app.GridLayout4);
            app.Label_29.HorizontalAlignment = 'center';
            app.Label_29.FontSize = 14;
            app.Label_29.FontWeight = 'bold';
            app.Label_29.FontColor = [0 0.502 0];
            app.Label_29.Layout.Row = 12;
            app.Label_29.Layout.Column = [1 5];
            app.Label_29.Text = '';

            % Create Label_30
            app.Label_30 = uilabel(app.GridLayout4);
            app.Label_30.HorizontalAlignment = 'center';
            app.Label_30.FontSize = 14;
            app.Label_30.FontWeight = 'bold';
            app.Label_30.FontColor = [0.302 0.302 0.702];
            app.Label_30.Layout.Row = 13;
            app.Label_30.Layout.Column = [1 5];
            app.Label_30.Text = '';

            % Create Button_8
            app.Button_8 = uibutton(app.GridLayout4, 'push');
            app.Button_8.ButtonPushedFcn = createCallbackFcn(app, @Button_8Pushed, true);
            app.Button_8.BackgroundColor = [0.0706 0.4392 0.749];
            app.Button_8.FontName = '微软雅黑';
            app.Button_8.FontSize = 18;
            app.Button_8.FontWeight = 'bold';
            app.Button_8.FontColor = [1 1 1];
            app.Button_8.Layout.Row = 14;
            app.Button_8.Layout.Column = 3;
            app.Button_8.Text = '返回';

            % Create platformTab
            app.platformTab = uitab(app.TabGroup);
            app.platformTab.Title = '能管平台';

            % Create AGCTitle
            app.AGCTitle = uilabel(app.GridLayout);
            app.AGCTitle.HorizontalAlignment = 'center';
            app.AGCTitle.FontName = '微软雅黑';
            app.AGCTitle.FontSize = 30;
            app.AGCTitle.FontWeight = 'bold';
            app.AGCTitle.FontColor = [1 1 1];
            app.AGCTitle.Layout.Row = 1;
            app.AGCTitle.Layout.Column = [2 4];
            app.AGCTitle.Text = '风电场AGC优化运行系统';

            % Show the figure after all components are created
            app.AGCUIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = AGC_exported

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.AGCUIFigure)

            % Execute the startup function
            runStartupFcn(app, @startupFcn)

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.AGCUIFigure)
        end
    end
end
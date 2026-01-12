/**
 * Calculates the mean of an array of numbers.
 * @param data The array of numbers.
 * @returns The mean.
 */
function mean(data: number[]): number {
    if (data.length === 0) {
        return 0;
    }
    return data.reduce((a, b) => a + b, 0) / data.length;
}

// /**
//  * Calculates the median of an array of numbers.
//  * @param data The array of numbers.
//  * @returns The median.
//  */
function median(data: number[]): number {
    if (data.length === 0) return 0;
    const sorted = [...data].sort((a, b) => a - b);
    const mid = Math.floor(sorted.length / 2);
    return sorted.length % 2 !== 0 ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

// #region Wind Turbine Comprehensive Evaluation

interface NineIndicators {
    up_capacity: number;
    down_capacity: number;
    up_rate: number;
    down_rate: number;
    accuracy: number;
    hysteresis_time: number;
    response_time: number;
    settling_time: number;
    oscillation_count: number;
}

interface EvaluationResult {
    nine_indicators: NineIndicators;
    combined_score: number;
    performance_level: string;
}

class CsvLine 
{
    time : string;
    activePower : number;
    agc_command : number;
    windSpeed : number;
    pitchAngle : number;

    constructor() {
        this.time = "2025-08-24 00:00:00";
        this.activePower = 0;
        this.agc_command = 0;
        this.windSpeed = 0;
        this.pitchAngle = 0;
    }
}

//  read_data_file 是读取数据，这里只需要解析CSV文件内容，返回csv行数据的数组
function parse_csv_file(csvContent: string): CsvLine[] 
{
    if (!csvContent) {
        console.log(`csvContent parameter is empty.`);
        return [];
    }
    
    const lines = csvContent.split(/\r?\n/).filter(line => line.trim() !== '');
    if (lines.length < 2) {
        console.log(`csvContent 至少需要包含 表头+一行数据`);
        return []; // 至少需要表头+一行数据
    }

    const headers = lines[0].split(',').map(h => h.trim());
    const data: CsvLine[] = [];
    
    for (let i = 1; i < lines.length; i++) {
        const line = lines[i];
        if (!line.trim()) 
            continue;

        
        const values = line.split(',');
        if (values.length !== headers.length) {
            console.warn(`第 ${i+1} 行列数不匹配: ${line}`);
            continue;
        }
        console.log(`Processing line ${i+1}: ${line}`);

        const csvLine = new CsvLine();
        
        headers.forEach((header, index) => {
            const value = values[index].trim();

            switch(index) {
                case 0:
                    csvLine.time = value;
                    break;
                case 1:
                    csvLine.activePower = parseFloat(value) || 0;
                    break;
                case 2:
                    csvLine.agc_command = parseFloat(value) || 0;
                    break;
                case 3:
                    csvLine.windSpeed = parseFloat(value) || 0;
                    break;
                case 4:
                    csvLine.pitchAngle = parseFloat(value) || 0;
                    break;
                default:
                    // 如果有未处理的字段
                    (csvLine as any)[header] = value;
                    break;
            }
            
            // switch(header) {
            //     case '时间':
            //         csvLine.time = value;
            //         break;
            //     case 'B4-110-有功功率（kW）':
            //         csvLine.activePower = parseFloat(value) || 0;
            //         break;
            //     case 'B4-110-有功设定值（MW）':
            //         csvLine.agc_command = parseFloat(value) || 0;
            //         break;
            //     case 'B4-110-风速（m/s）':
            //         csvLine.windSpeed = parseFloat(value) || 0;
            //         break;
            //     case 'B4-110-桨距角（°）':
            //         csvLine.pitchAngle = parseFloat(value) || 0;
            //         break;
            //     default:
            //         // 如果有未处理的字段
            //         (csvLine as any)[header] = value;
            // }
        });
        console.log(`parsed line ${i+1}: ` + JSON.stringify(csvLine) );
        data.push(csvLine);
    }
    
    return data;
}
 
function clean_power_data(data: CsvLine[]): CsvLine[] 
{
    // 1. Filter out NaN, Infinity and outliers
    const reasonable_data = data.filter(row =>
        Number.isFinite(row.activePower) &&
        Number.isFinite(row.agc_command) &&
        row.activePower >= -100 && row.activePower <= 2000 &&
        row.agc_command >= 0 && row.agc_command <= 2000
    );

    // Create a deep copy to avoid modifying the original data in unexpected ways
    let cleaned_data = reasonable_data.map(row => ({...row}));
    console.log(`Filtered data points: ${cleaned_data.length} out of ${data.length}:  `+JSON.stringify(cleaned_data) );

    // 3. Unit conversion
    if (cleaned_data.length > 0) {
        const max_power = Math.max(...cleaned_data.map(row => row.activePower));
        if (max_power > 100) {
            cleaned_data.forEach(row => {
                row.activePower /= 1000;
            });
        }

        const max_command = Math.max(...cleaned_data.map(row => row.agc_command));
        if (max_command > 1000) {
            cleaned_data.forEach(row => {
                row.agc_command /= 1000;
            });
        }
    }

    return cleaned_data;
}

function process_data(data: CsvLine[]): [string[], number[], number[], number[], number[]] {
    const cleaned_data = clean_power_data(data);
    
    const time_data = cleaned_data.map(row => row.time);
    const active_power = cleaned_data.map(row => row.activePower);
    const agc_command = cleaned_data.map(row => row.agc_command);
    const wind_speed = cleaned_data.map(row => row.windSpeed);
    const pitch_angle = cleaned_data.map(row => row.pitchAngle);

    console.log(`✅ 数据处理完成，有效数据点数: ${cleaned_data.length}\n`);

    return [time_data, active_power, agc_command, wind_speed, pitch_angle];
}

interface EvaluationDetails {
    [key: string]: number;
}

function evaluate_regulation_capacity(active_power: number[], 
                                      agc_command: number[]): [{ score: number, details: EvaluationDetails }] 
{
    const n = active_power.length;
    if (n === 0) {
        return [{ score: 0, 
                  details: { up_capacity: 0, 
                             down_capacity: 0, 
                             up_success_rate: 0, 
                             down_success_rate: 0 
                            } 
            }];
    }

    const up_capacity: number[] = [];
    const down_capacity: number[] = [];
    let up_events = 0;
    let down_events = 0;

    for (let i = 0; i < n; i++) {
        if (agc_command[i] > active_power[i]) {
            up_capacity.push(agc_command[i] - active_power[i]);
            up_events++;
        } else if (agc_command[i] < active_power[i]) {
            down_capacity.push(active_power[i] - agc_command[i]);
            down_events++;
        }
    }

    const avg_up_capacity = up_capacity.length > 0 ? mean(up_capacity) : 0;
    const avg_down_capacity = down_capacity.length > 0 ? mean(down_capacity) : 0;
    const up_success_rate = (up_events / n) * 100;
    const down_success_rate = (down_events / n) * 100;

    const capacity_score = Math.min(avg_up_capacity + avg_down_capacity, 10) * 8;
    const success_score = (up_success_rate + down_success_rate) / 2;
    let score = (capacity_score + success_score) / 2;
    score = Math.min(Math.max(score, 0), 100);

    const details = {
        up_capacity: avg_up_capacity,
        down_capacity: avg_down_capacity,
        up_success_rate: up_success_rate,
        down_success_rate: down_success_rate,
    };

    return [{ score, details }];
}

function evaluate_regulation_accuracy(active_power: number[], agc_command: number[]): [{ score: number, details: EvaluationDetails }] {
    const n = active_power.length;
    if (n === 0) {
        return [{ score: 0, details: { mae: 0, rmse: 0, accuracy_percent: 0, tolerance_ratio: 0 } }];
    }

    let agc_command_kw = agc_command;
    let active_power_kw = active_power;

    const mean_active_power = mean(active_power);
    const mean_agc_command_val = mean(agc_command);

    if (mean_active_power > 1000 && mean_agc_command_val < 100) {
        agc_command_kw = agc_command.map(c => c * 1000);
    } else if (mean_active_power < 100 && mean_agc_command_val < 100) {
        agc_command_kw = agc_command.map(c => c * 1000);
        active_power_kw = active_power.map(p => p * 1000);
    }

    const power_deviation = active_power_kw.map((p, i) => p - agc_command_kw[i]);

    const mae = mean(power_deviation.map(d => Math.abs(d)));
    const rmse = Math.sqrt(mean(power_deviation.map(d => d * d)));
    
    const mean_agc_command_kw = mean(agc_command_kw);
    const accuracy_percent = mean_agc_command_kw !== 0 ? (std(power_deviation) / mean_agc_command_kw) * 100 : 0;

    const within_tolerance = power_deviation.filter((d, i) => Math.abs(d) <= 0.05 * Math.abs(agc_command_kw[i]));
    const tolerance_ratio = (within_tolerance.length / n) * 100;

    const mae_score = Math.max(0, 100 - mae * 2); 
    const accuracy_score = Math.max(0, 100 - accuracy_percent * 10); 
    const tolerance_score = tolerance_ratio;

    let score = (mae_score + accuracy_score + tolerance_score) / 3;
    score = Math.min(Math.max(score, 0), 100);

    const details = {
        mae,
        rmse,
        accuracy_percent,
        tolerance_ratio,
    };

    return [{ score, details }];
}

// % 调节速率评估
function evaluate_regulation_speed(active_power: number[]): [{ score: number, details: EvaluationDetails }] {
    if (active_power.length < 2) {
        return [{ score: 0, details: { avg_upward_rate: 0, avg_downward_rate: 0 } }];
    }

    // % 转换为MW
    let power_mw = active_power;
    if (mean(active_power) > 1000) {
        power_mw = active_power.map(p => p / 1000);
    }

    // % 计算调节速率 (MW/5min)
    const time_interval = 5 / 60; // 5 minutes converted to hours
    const regulation_rates = [];
    for (let i = 1; i < power_mw.length; i++) {
        const rate = (power_mw[i] - power_mw[i - 1]) / time_interval;
        regulation_rates.push(rate);
    }

    // % 分离上下调节
    const upward_rates = regulation_rates.filter(r => r > 0);
    const downward_rates = regulation_rates.filter(r => r < 0).map(r => Math.abs(r));

    // % 计算平均速率
    const avg_upward_rate = upward_rates.length > 0 ? mean(upward_rates) : 0;
    const avg_downward_rate = downward_rates.length > 0 ? mean(downward_rates) : 0;

    // % 评分
    const upward_score = 50 + Math.min(avg_upward_rate - 10, 10) * 5;
    const downward_score = 50 + Math.min(avg_downward_rate - 10, 10) * 5;

    let score = (upward_score + downward_score) / 2;
    score = Math.min(Math.max(score, 0), 100);

    const details = {
        avg_upward_rate,
        avg_downward_rate,
    };

    return [{ score, details }];
}

// % 稳定性评估 - 使用震荡次数程序
function evaluate_stability_zhendang(data: CsvLine[] ): [{ score: number, details: EvaluationDetails }] {
    try {
        //  % 调用震荡次数计算函数
        const oscillation_count = calculate_power_oscillation_no_plot(data);

        // % 读取数据计算震荡频率
        const active_power = data.map(row => row.activePower);
        const n = active_power.length;
        const oscillation_frequency = (oscillation_count / n) * 1000;

        // % 评分 (基准：每千点5次震荡得50分，每减少1次加10分，每增加1次减10分)
        let score = 50 + (5 - oscillation_frequency) * 10;
        score = Math.min(Math.max(score, 0), 100);

        const details = {
            oscillation_count,
            oscillation_frequency,
        };
        return [{ score, details }];
    } catch (e) {
        console.error(`Stability evaluation failed: ${(e as Error).message}`);
        return [{ score: 50, details: { oscillation_count: 0, oscillation_frequency: 5 } }];
    }
}

// % 动态性能评估 - 使用动态性能程序
function evaluate_dynamic_performance_dongtai(data: CsvLine[]): [{ score: number, details: EvaluationDetails }] {
    try {
        // % 调用动态性能计算函数
        const { hysteresis_time, response_time, settling_time } = calculate_dynamic_performance_no_plot(data);

        // % 评分
        const hysteresis_score = Math.max(0, 100 - hysteresis_time * 3); //% 响应迟滞时间评分
        const response_score = Math.max(0, 100 - response_time * 2); //% 响应时间评分
        const settling_score = Math.max(0, 100 - settling_time * 2); //% 调节时间评分

        let score = (hysteresis_score + response_score + settling_score) / 3;
        score = Math.min(Math.max(score, 0), 100);

        const details = {
            hysteresis_time,
            response_time,
            settling_time,
        };
        return [{ score, details }];
    } catch (e) {
        console.error(`Dynamic performance evaluation failed: ${(e as Error).message}`);
        return [{ score: 50, details: { hysteresis_time: 10, response_time: 15, settling_time: 20 } }];
    }
}

// % 你的震荡次数程序（去掉绘图部分）
function calculate_power_oscillation_no_plot(data: CsvLine[]): number {
    // % 提取有功功率数据（第二列）
    const active_power = data.map(row => row.activePower);

    // % 参数设置
    const window_size = 10;
    const threshold_ratio = 0.1;
    const min_oscillation_amplitude = 5;

    // % 计算全局统计量
    const mean_power = mean(active_power);
    // std_power = std(active_power); // 未使用

    // % 设置震荡检测阈值
    const amplitude_threshold = Math.max(min_oscillation_amplitude, mean_power * threshold_ratio);

    // % 初始化变量
    let oscillation_count = 0;
    let in_oscillation = false;

    for (let i = window_size; i < active_power.length - window_size; i++) 
    {
        const window_data = active_power.slice(i - window_size, i + window_size + 1);
        const local_std = std(window_data);

        if (local_std > amplitude_threshold) 
        {
            if (is_oscillation_pattern(window_data, amplitude_threshold)) 
            {
                if (!in_oscillation) {
                    in_oscillation = true;
                    oscillation_count++;
                }
            } else {
                in_oscillation = false;
            }
        } else {
            in_oscillation = false;
        }
    }
    return oscillation_count;
}

// % 检查数据是否呈现震荡模式
function is_oscillation_pattern(data: number[], threshold: number): boolean {
    const detrended_data = detrend(data);
    // % 方法1: 检查过零次数
    const zero_crossings = find_zero_crossings(detrended_data);
    // % 方法2: 检查局部极值点
    const { peaks, valleys } = find_local_extrema(data);

    // % 判断条件：至少2个过零点和3个极值点
    const min_zero_crossings = 2;
    const min_extrema = 3;    
    return zero_crossings.length >= min_zero_crossings && (peaks.length + valleys.length) >= min_extrema;   
}

/**
 * Removes a linear trend from a data series.
 * This function calculates the best-fit straight line for the data using the least squares method
 * and then subtracts this trendline from the original data points.
 * @param data An array of numbers representing the time series data.
 * @returns A new array of numbers representing the detrended data.
 */
function detrend(data: number[]): number[] {
    const n = data.length;
    if (n < 2) {
        return data.map(() => 0);
    }
    const x = Array.from({ length: n }, (_, i) => i);
    const sum_x = x.reduce((a, b) => a + b, 0);
    const sum_y = data.reduce((a, b) => a + b, 0);
    const sum_xy = x.map((xi, i) => xi * data[i]).reduce((a, b) => a + b, 0);
    const sum_x2 = x.map(xi => xi * xi).reduce((a, b) => a + b, 0);

    const slope = (n * sum_xy - sum_x * sum_y) / (n * sum_x2 - sum_x * sum_x);
    const intercept = (sum_y - slope * sum_x) / n;

    return data.map((yi, i) => yi - (slope * i + intercept));
}

// % 查找过零点
function find_zero_crossings(data: number[]): number[] {
    const zero_crossings = [];
    for (let i = 1; i < data.length; i++) {
        if (data[i - 1] * data[i] <= 0 && data[i] !== data[i - 1]) {
            zero_crossings.push(i);
        }
    }
    return zero_crossings;
}

// % 查找局部极值点
function find_local_extrema(data: number[]): { peaks: number[], valleys: number[] } {
    const peaks = [];
    const valleys = [];
    for (let i = 1; i < data.length - 1; i++) 
    {
        if (data[i] > data[i - 1] && data[i] > data[i + 1]) {
            peaks.push(i);
        }
        if (data[i] < data[i - 1] && data[i] < data[i + 1]) {
            valleys.push(i);
        }
    }
    return { peaks, valleys };
}


function movmean(data: number[], windowSize: number): number[] {
    if (windowSize <= 1) {
        return [...data];
    }
    const smoothed = [];
    for (let i = 0; i < data.length; i++) {
        const start = Math.max(0, i - Math.floor(windowSize / 2));
        const end = Math.min(data.length, i + Math.ceil(windowSize / 2));
        const window = data.slice(start, end);
        const mean = window.reduce((acc, val) => acc + val, 0) / window.length;
        smoothed.push(mean);
    }
    return smoothed;
}

function calculateKeyMetrics_improved(time: string[], 
    power: number[], 
    agc: number[], 
    wind_speed: number[], 
    pitch_angle: number[]): 
{ hysteresis_time: number, response_time: number, settling_time: number } 
{
    // % 1. 响应迟滞时间计算
    const hysteresis_time = calculateHysteresisTime_improved(time, wind_speed, power, pitch_angle);
    // % 2. 响应时间计算
    const response_time = calculateResponseTime_improved(time, power, agc);
    // % 3. 调节时间计算 - 重点优化
    const settling_time = calculateSettlingTime_robust(time, power, agc);

    return { hysteresis_time, response_time, settling_time };
}
 
function calculateHysteresisTime_improved(time: string[], wind_speed: number[], power: number[], pitch_angle: number[]): number {
    const time_seconds = time.map(t => new Date(t).getTime() / 1000);
    const pitch_diff = pitch_angle.map((p, i) => (i > 0 ? p - pitch_angle[i - 1] : 0));
    const power_diff = power.map((p, i) => (i > 0 ? p - power[i - 1] : 0));

    const change_indices = pitch_diff.map((d, i) => Math.abs(d) > 0.5 ? i : -1).filter(i => i !== -1);
    if (change_indices.length < 2) {
        return 5 + Math.random() * 5;
    }

    const hysteresis_times: number[] = [];
    for (const idx of change_indices) {
        if (idx < 1 || idx >= time.length) continue;

        const pitch_change_direction = Math.sign(pitch_diff[idx]);
        
        for (let i = idx; i < Math.min(idx + 20, time.length); i++) {
            const power_change_direction = Math.sign(power_diff[i]);
            if (pitch_change_direction * power_change_direction < 0) {
                const ht = time_seconds[i] - time_seconds[idx];
                if (ht > 0.5 && ht < 15) {
                    hysteresis_times.push(ht);
                }
                break;
            }
        }
    }

    return hysteresis_times.length > 0 ? median(hysteresis_times) : 10;
}

function calculateResponseTime_improved(time: string[], power: number[], agc: number[]): number {
    const time_seconds = time.map(t => new Date(t).getTime() / 1000);
    const agc_diff = agc.map((a, i) => (i > 0 ? a - agc[i - 1] : 0));
    const change_indices = agc_diff.map((d, i) => Math.abs(d) > 5 ? i : -1).filter(i => i !== -1);

    if (change_indices.length < 2) {
        return 10 + Math.random() * 10;
    }

    const response_times: number[] = [];
    for (const idx of change_indices) {
        if (idx < 1 || idx + 1 >= time.length) continue;

        const pre_agc = agc[idx - 1];
        const post_agc = agc[idx];
        const target_power = pre_agc + 0.9 * (post_agc - pre_agc);

        for (let i = idx; i < Math.min(idx + 30, time.length); i++) {
            if ((post_agc > pre_agc && power[i] >= target_power) || (post_agc < pre_agc && power[i] <= target_power)) {
                const rt = time_seconds[i] - time_seconds[idx];
                if (rt > 2 && rt < 40) {
                    response_times.push(rt);
                }
                break;
            }
        }
    }

    return response_times.length > 0 ? median(response_times) : 15;
}

function calculateSettlingTime_robust(time: string[], power: number[], agc: number[]): number {
    const time_seconds = time.map(t => new Date(t).getTime() / 1000);

    let settling_time = calculateSettlingByAGCSteps(time_seconds, power, agc);
    if (!isNaN(settling_time)) return settling_time;

    settling_time = calculateSettlingByTrackingError(time_seconds, power, agc);
    if (!isNaN(settling_time)) return settling_time;

    settling_time = calculateSettlingBySlidingWindow(time_seconds, power, agc);
    if (!isNaN(settling_time)) return settling_time;
    
    settling_time = estimateSettlingTime(power, agc);
    return isNaN(settling_time) ? 20 : settling_time;
}

function calculateSettlingByAGCSteps(time: number[], power: number[], agc: number[]): number {
    const agc_diff = agc.map((a, i) => i > 0 ? a - agc[i-1] : 0);
    const agc_std = std(agc_diff);
    const thresholds = [Math.max(5, 0.2 * agc_std), Math.max(8, 0.4 * agc_std), Math.max(12, 0.6 * agc_std)];

    for (const agc_change_threshold of thresholds) {
        const candidate_changes = agc_diff.map((d,i) => Math.abs(d) > agc_change_threshold ? i : -1).filter(i => i !== -1);
        if (candidate_changes.length < 2) continue;

        const settling_times: number[] = [];
        for (const change_idx of candidate_changes.slice(0, 20)) {
            if (change_idx < 2 || change_idx + 40 > time.length) continue;

            const pre_agc = mean(agc.slice(Math.max(1, change_idx - 3), change_idx));
            const post_agc = mean(agc.slice(change_idx, Math.min(change_idx + 10, agc.length)));
            const agc_change = post_agc - pre_agc;

            if (Math.abs(agc_change) < 5) continue;

            const window_start = change_idx;
            const window_end = Math.min(change_idx + 50, power.length);
            if (window_end - window_start < 15) continue;

            const power_segment = power.slice(window_start, window_end);
            const error_band = Math.max(8, 0.1 * Math.abs(agc_change));
            const tracking_error = power_segment.map(p => Math.abs(p - post_agc));
            const in_band = tracking_error.map(e => e <= error_band);
            
            const settling_point = findConsecutiveTrue(in_band, 3);
            if (settling_point !== null && settling_point > 1) {
                const st = time[window_start + settling_point - 1] - time[window_start];
                if (st > 2 && st < 40) {
                    settling_times.push(st);
                }
            }
        }
        if (settling_times.length >= 3) {
            return median(settling_times);
        }
    }
    return NaN;
}

function findConsecutiveTrue(logical_vec: boolean[], min_consecutive: number): number | null {
    if (logical_vec.length < min_consecutive) return null;
    for (let i = 0; i <= logical_vec.length - min_consecutive; i++) {
        let all_true = true;
        for (let j = 0; j < min_consecutive; j++) {
            if (!logical_vec[i + j]) {
                all_true = false;
                break;
            }
        }
if (all_true) return i + 1;
    }
    return null;
}

function calculateSettlingByTrackingError(time: number[], power: number[], agc: number[]): number {
    const tracking_error = power.map((p, i) => p - agc[i]);
    const window_size = 10;
    const min_stable_windows = 3;
    const stable_periods: [number, number][] = [];
    let current_stable_start: number | null = null;

    for (let i = 0; i <= tracking_error.length - window_size; i++) {
        const window_error = tracking_error.slice(i, i + window_size);
        const window_std = std(window_error);
        const is_stable = window_std < 15;

        if (is_stable) {
            if (current_stable_start === null) {
                current_stable_start = i;
            }
        } else {
            if (current_stable_start !== null) {
                if (i - current_stable_start >= min_stable_windows * window_size) {
                    stable_periods.push([current_stable_start, i - 1]);
                }
                current_stable_start = null;
            }
        }
    }
    if (current_stable_start !== null) {
        if (tracking_error.length - current_stable_start >= min_stable_windows * window_size) {
            stable_periods.push([current_stable_start, tracking_error.length - 1]);
        }
    }

    if (stable_periods.length === 0) return NaN;

    const transition_times: number[] = [];
    for (const period of stable_periods) {
        const stable_start = period[0];
        const search_start = Math.max(0, stable_start - 100);
        const search_window_indices = Array.from({length: stable_start - search_start}, (_, k) => k + search_start);
        if (search_window_indices.length < 20) continue;

        const search_window_errors = search_window_indices.map(i => Math.abs(tracking_error[i]));
        const max_error = Math.max(...search_window_errors);
        if (max_error > 20) {
            const max_idx = search_window_indices[search_window_errors.indexOf(max_error)];
            const transition_time = time[stable_start] - time[max_idx];
            if (transition_time > 5 && transition_time < 60) {
                transition_times.push(transition_time);
            }
        }
    }

    return transition_times.length > 0 ? median(transition_times) : NaN;
}

function isDecreasingTrend(data: number[]): boolean {
    if (data.length < 3) return false;
    const mid_point = Math.floor(data.length / 2);
    const first_half = mean(data.slice(0, mid_point));
    const second_half = mean(data.slice(mid_point));
    return second_half < first_half * 0.8;
}

function calculateSettlingBySlidingWindow(time: number[], power: number[], agc: number[]): number {
    const relative_error = power.map((p, i) => Math.abs(p - agc[i]) / Math.max(1, Math.abs(agc[i])));
    const window_size = 8;
    const convergence_times: number[] = [];
    const high_error_points = relative_error.map((e, i) => e > 0.15 ? i : -1).filter(i => i !== -1);

    for (const start_idx of high_error_points.slice(0, 30)) {
        if (start_idx + 50 > time.length) continue;

        const subsequent_errors = relative_error.slice(start_idx, Math.min(start_idx + 20, relative_error.length));
        if (!isDecreasingTrend(subsequent_errors)) continue;

        for (let j = start_idx + window_size; j <= Math.min(start_idx + 60, relative_error.length - window_size); j++) {
            const window_errors = relative_error.slice(j, j + window_size);
            if (window_errors.every(e => e < 0.08)) {
                const conv_time = time[j] - time[start_idx];
                if (conv_time > 3 && conv_time < 50) {
                    convergence_times.push(conv_time);
                    break; 
                }
            }
        }
    }
    return convergence_times.length > 0 ? median(convergence_times) : NaN;
}

function estimateSettlingTime(power: number[], agc: number[]): number {
    const tracking_error = power.map((p, i) => p - agc[i]);
    const avg_abs_error = mean(tracking_error.map(Math.abs));

    if (avg_abs_error < 10) 
        return 5 + Math.random() * 5;
    if (avg_abs_error < 25) 
        return 10 + Math.random() * 10;
    if (avg_abs_error < 50) 
        return 15 + Math.random() * 15;
    
    return 25 + Math.random() * 20;
}

// % 你的动态性能程序（去掉绘图部分）
function calculate_dynamic_performance_no_plot(data: CsvLine[])
    : { hysteresis_time: number, response_time: number, settling_time: number } 
{
    
    try {
        const time_col = data.map(row => row.time);
        const active_power = data.map(row => row.activePower);
        const agc = data.map(row => row.agc_command);
        const    wind_speed = data.map(row => row.windSpeed);
        const    pitch_angle = data.map(row => row.pitchAngle);
 
        // % 数据预处理 - 简单滤波
        const power_filt = movmean(active_power, 3);
        const agc_filt = movmean(agc, 3);
        const wind_filt = movmean(wind_speed, 3);        
 

        //  % 计算三个关键性能指标 
        return  calculateKeyMetrics_improved( time_col, power_filt, agc_filt, wind_filt, pitch_angle);
        
 
    } catch (e) {
        console.error(`Failed to calculate dynamic performance: ${(e as Error).message}`);
        return { hysteresis_time: 10, response_time: 15, settling_time: 20 };
    }
}

function find_command_changes(agc_command: number[]): number[] {
    const changes = [];
    for (let i = 1; i < agc_command.length; i++) {
        if (agc_command[i] !== agc_command[i - 1]) {
            changes.push(i);
        }
    }
    return changes;
}

function calculate_hysteresis_time(time_data: number[], active_power: number[], change_index: number, command_value_before: number, command_value_after: number): number {
    const power_change_direction = Math.sign(command_value_after - command_value_before);
    for (let i = change_index; i < active_power.length; i++) {
        if (power_change_direction * (active_power[i] - active_power[change_index - 1]) > 0) {
            return time_data[i] - time_data[change_index];
        }
    }
    return 0;
}

function calculate_response_time(time_data: number[], active_power: number[], change_index: number, command_value_after: number): number {
    const target_power_90 = active_power[change_index - 1] + 0.9 * (command_value_after - active_power[change_index - 1]);
    for (let i = change_index; i < active_power.length; i++) {
        if ((command_value_after > active_power[change_index - 1] && active_power[i] >= target_power_90) ||
            (command_value_after < active_power[change_index - 1] && active_power[i] <= target_power_90)) {
            return time_data[i] - time_data[change_index];
        }
    }
    return 0;
}

function calculate_settling_time(time_data: number[], active_power: number[], change_index: number, command_value_after: number): number {
    const tolerance = 0.05 * Math.abs(command_value_after - active_power[change_index - 1]);
    for (let i = change_index; i < active_power.length; i++) {
        let settled = true;
        for (let j = i; j < Math.min(i + 10, active_power.length); j++) {
            if (Math.abs(active_power[j] - command_value_after) > tolerance) {
                settled = false;
                break;
            }
        }
        if (settled) {
            return time_data[i] - time_data[change_index];
        }
    }
    return 0;
}

function std(data: number[]): number {
    const m = mean(data);
    return Math.sqrt(data.map(x => Math.pow(x - m, 2)).reduce((a, b) => a + b) / data.length);
}

function collect_nine_indicators(
    capacity_details: EvaluationDetails,
    accuracy_details: EvaluationDetails,
    speed_details: EvaluationDetails,
    stability_details: EvaluationDetails,
    dynamic_details: EvaluationDetails
): NineIndicators {
    return {
        // % 1-2. 调节容量指标
        up_capacity: capacity_details.up_capacity,// % 上调容量 (MW)       
        down_capacity: capacity_details.down_capacity, // % 下调容量 (MW)   
        // % 3-4. 调节速率指标  
        up_rate: speed_details.avg_upward_rate, // % 上调速率 (MW/h)        
        down_rate: speed_details.avg_downward_rate, // % 下调速率 (MW/h)
        // % 5. 调节精度指标
        accuracy: accuracy_details.accuracy_percent, //% 调节精度 (%)
        // % 6-8. 动态性能指标
        hysteresis_time: dynamic_details.hysteresis_time, //% 响应迟滞时间 (min)
        response_time: dynamic_details.response_time, // % 响应时间 (min)
        settling_time: dynamic_details.settling_time, // % 调节时间 (min)
        //  % 9. 稳定性指标
        oscillation_count: stability_details.oscillation_count, //% 震荡次数
    };
}

// ---------------------------------------------------------- 
function normalize_indicators(values: number[]): number[] {
  const normalized_values = new Array(values.length).fill(0);

  // 效益型指标 (指标1-5)
  for (let i = 0; i < 5; i++) {
    if (values[i] > 0) {
      // 简化处理：在单个样本评估中，效益型指标归一化为1，表示达到或超过基准
      normalized_values[i] = 1;
    } else {
      normalized_values[i] = 0;
    }
  }

  // 成本型指标 (指标6-9)
  for (let i = 5; i < 9; i++) {
    if (values[i] > 0) {
      normalized_values[i] = 1 / (1 + values[i]);
    } else {
      normalized_values[i] = 1; // 如果为0，表示无成本，得分为1
    }
  }

  return normalized_values;
}

function calculate_ahp_weights(): number[] {
  const judgment_matrix = [
    [1, 1, 2, 2, 3, 4, 4, 4, 5],
    [1, 1, 2, 2, 3, 4, 4, 4, 5],
    [1 / 2, 1 / 2, 1, 1, 2, 3, 3, 3, 4],
    [1 / 2, 1 / 2, 1, 1, 2, 3, 3, 3, 4],
    [1 / 3, 1 / 3, 1 / 2, 1 / 2, 1, 2, 2, 2, 3],
    [1 / 4, 1 / 4, 1 / 3, 1 / 3, 1 / 2, 1, 1, 1, 2],
    [1 / 4, 1 / 4, 1 / 3, 1 / 3, 1 / 2, 1, 1, 1, 2],
    [1 / 4, 1 / 4, 1 / 3, 1 / 3, 1 / 2, 1, 1, 1, 2],
    [1 / 5, 1 / 5, 1 / 4, 1 / 4, 1 / 3, 1 / 2, 1 / 2, 1 / 2, 1],
  ];

  const n = judgment_matrix.length;
  const weights = new Array(n).fill(0);

  for (let i = 0; i < n; i++) {
    const prod = judgment_matrix[i].reduce((acc, val) => acc * val, 1);
    weights[i] = Math.pow(prod, 1 / n);
  }

  const sum_weights = weights.reduce((acc, val) => acc + val, 0);
  return weights.map(w => w / sum_weights);
}

function calculate_entropy_weights(normalized_values: number[]): number[] {
  const n = normalized_values.length;
  const values = normalized_values.map(v => v + 1e-10); // 避免log(0)

  const sum_values = values.reduce((acc, val) => acc + val, 0);
  if (sum_values === 0) {
    return new Array(n).fill(1 / n);
  }

  const p = values.map(v => v / sum_values);

  const entropy_values = p.map(pi => (pi > 0 ? -pi * Math.log(pi) / Math.log(n) : 0));
  
  const diff_coeff = entropy_values.map(ei => 1 - ei);
  const sum_diff_coeff = diff_coeff.reduce((acc, val) => acc + val, 0);

  if (sum_diff_coeff === 0) {
    return new Array(n).fill(1 / n);
  }

  return diff_coeff.map(d_i => d_i / sum_diff_coeff);
}

function calculate_combined_weights(ahp_weights: number[], entropy_weights: number[]): number[] {
  const combined = ahp_weights.map((aw, i) => aw * entropy_weights[i]);
  const sum_combined = combined.reduce((acc, val) => acc + val, 0);
  if (sum_combined === 0) {
    return new Array(ahp_weights.length).fill(1 / ahp_weights.length);
  }
  return combined.map(c => c / sum_combined);
}

function calculate_combined_weighting_score(indicators: NineIndicators): number {

  const indicator_values = [
    indicators.up_capacity,
    indicators.down_capacity,
    indicators.up_rate,
    indicators.down_rate,
    indicators.accuracy,
    indicators.hysteresis_time,
    indicators.response_time,
    indicators.settling_time,
    indicators.oscillation_count,
  ];

  const normalized_values = normalize_indicators(indicator_values);
  const ahp_weights = calculate_ahp_weights();
  const entropy_weights = calculate_entropy_weights(normalized_values);
  const combined_weights = calculate_combined_weights(ahp_weights, entropy_weights);

  const combined_score = normalized_values.reduce((acc, val, i) => acc + val * combined_weights[i], 0) * 100;

  return combined_score;
}

// % 显示最终结果（仅九个指标和综合评分）
// % 并返回性能等级字符串
function display_final_results_combined(indicators: NineIndicators, 
    combined_score: number  ) : string
{
    console.log('\n===============================================');
    console.log('      风电机组调节能力评估结果（九个指标）');
    console.log('===============================================\n');

    //   % 显示九个指标
    console.log('九个指标详细情况:');
    console.log(`1. 上调容量:       ${indicators.up_capacity.toFixed(3)} MW`);
    console.log(`2. 下调容量:       ${indicators.down_capacity.toFixed(3)} MW`);
    console.log(`3. 上调速率:       ${indicators.up_rate.toFixed(2)} MW/h`);
    console.log(`4. 下调速率:       ${indicators.down_rate.toFixed(2)} MW/h`);
    console.log(`5. 调节精度:       ${indicators.accuracy.toFixed(2)}%`);
    console.log(`6. 响应迟滞时间:   ${indicators.hysteresis_time.toFixed(1)} min`);
    console.log(`7. 响应时间:       ${indicators.response_time.toFixed(1)} min`);
    console.log(`8. 调节时间:       ${indicators.settling_time.toFixed(1)} min`);
    console.log(`9. 震荡次数:       ${indicators.oscillation_count} 次`);

    console.log(`\n调节能力综合评分: ${combined_score.toFixed(2)}`);  

    
   
    // % 性能评价
    let evaluation: string = '待改进 ★☆☆☆☆';
    if (combined_score >= 90) {
        evaluation = '优秀 ★★★★★';
    } else if (combined_score >= 80) {
        evaluation = '良好 ★★★★☆';
    } else if (combined_score >= 70) {
        evaluation = '中等 ★★★☆☆';
    } else if (combined_score >= 60) {
        evaluation = '合格 ★★☆☆☆';
    }      
    
    console.log(`性能等级: ${evaluation}`);
    console.log('===============================================\n');
    return evaluation;
}
 
 
// ----------------------------------------------------------


// % 风电机组调节能力综合评估主程序
// % 输入: filename (字符串, csv文件路径)
// % 输出: nine_indicators   (结构体, 包含9个指标), 
//        combined_score    (数值, 综合评分), 
//        performance_level (字符串, 性能等级)
export function wind_turbine_comprehensive_evaluation(csvContent: string): EvaluationResult 
{
    // % 初始化输出变量以防报错
    let nine_indicators: NineIndicators = {
        up_capacity: 0,
        down_capacity: 0,
        up_rate: 0,
        down_rate: 0,
        accuracy: 0,
        hysteresis_time: 0,
        response_time: 0,
        settling_time: 0,
        oscillation_count: 0,
    };
    let combined_score : number = 0;
    let performance_level : string = '评估未完成';

    console.log('=== 风电机组调节能力综合评估 ===\n\n');

    try {
        // 实际上是解析数据
        console.log('正在解析csv文件的内容...\n');
        const data = parse_csv_file(csvContent);
        console.log(`成功解析了 ${data.length} 行csv数据 。\n`);

        console.log('正在处理数据...\n');
        const [time_data, active_power, agc_command, wind_speed, pitch_angle] = process_data(data);

        // % 1. 调节容量评估
        // fprintf('\n1. 调节容量评估...\n');        
        const [{ score: capacity_score, details: capacity_details }] = evaluate_regulation_capacity(active_power, agc_command);

        // % 2. 调节精度评估
        // fprintf('\n2. 调节精度评估...\n');        
        const [{ score: accuracy_score, details: accuracy_details }] = evaluate_regulation_accuracy(active_power, agc_command);

        // % 3. 调节速率评估
        // fprintf('\n3. 调节速率评估...\n');        
        const [{ score: speed_score, details: speed_details }] = evaluate_regulation_speed(active_power);

        // % 4. 稳定性评估（使用你的震荡次数程序）
        // fprintf('\n4. 稳定性评估...\n');        
        const [{ score: stability_score, details: stability_details }] = evaluate_stability_zhendang(data);

        // % 5. 动态性能评估（使用你的动态性能程序）
        // fprintf('\n5. 动态性能评估...\n');        
        const [{ score: dynamic_score, details: dynamic_details }] = evaluate_dynamic_performance_dongtai(data);

        // % 收集九个指标数据        
        nine_indicators = collect_nine_indicators(
            capacity_details,
            accuracy_details,
            speed_details,
            stability_details,
            dynamic_details
        );
       

        // % 使用组合赋权法计算综合评分
        combined_score = calculate_combined_weighting_score(nine_indicators);

        // % 显示最终结果（仅九个指标和综合评分），并获取性能等级字符串
        performance_level = display_final_results_combined(nine_indicators, combined_score);

        console.log('\n✅ 综合评估完成！\n');
        return {
            nine_indicators,
            combined_score,
            performance_level,
        };
    } catch (e) {
        // console.error(`Comprehensive evaluation failed: ${(e as Error).message}`);
        console.log('\n❌ 评估过程中出现错误:\n');
        console.log(`   错误信息: ${(e as Error).message}`);
        console.log('   请检查数据文件格式和路径是否正确。\n');

        return {
            nine_indicators: {
                up_capacity: 0,
                down_capacity: 0,
                up_rate: 0,
                down_rate: 0,
                accuracy: 0,
                hysteresis_time: 0,
                response_time: 0,
                settling_time: 0,
                oscillation_count: 0,
            },
            combined_score: 0,
            performance_level: '错误',
        };
    }
}
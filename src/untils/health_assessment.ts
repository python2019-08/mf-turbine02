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

/**
 * Calculates the degradation value based on data and a normal range.
 * @param data The input data point.
 * @param range A tuple representing the normal range [min, max].
 * @returns The degradation value, clamped between 0 and 1.
 */
function calculateDegradation(data: number, range: [number, number]): number {
    const [minv, maxv] = range;
    const rngv = maxv - minv;

    if (rngv === 0) {
        return data === minv ? 0 : 1;
    }

    let degradation = 0;
    if (data < minv) {
        degradation = Math.abs(data - minv) / rngv;
    } else if (data > maxv) {
        degradation = Math.abs(data - maxv) / rngv;
    }

    // Clamp degradation to the [0, 1] range
    return Math.max(0, Math.min(1, degradation));
}

interface CloudParams {
    Ex: number;
    En: number;
    He: number;
}

/**
 * Performs a cloud model assessment.
 * @param degradation_data An array of degradation values.
 * @param cloud_params Parameters for the cloud model.
 * @returns An object containing membership degrees and the assessment result.
 */
function cloudAssessment(degradation_data: number[], cloud_params: CloudParams[]): { membership_degrees: number[], assessment_result: number[] } {
    const n_status = cloud_params.length;
    let membership_degrees = new Array(n_status).fill(0);
    const overall = mean(degradation_data);

    for (let s = 0; s < n_status; s++) {
        const { Ex, En } = cloud_params[s];
        membership_degrees[s] = Math.exp(-Math.pow(overall - Ex, 2) / (2 * Math.pow(En, 2)));
    }

    // Normalize
    const sum_degrees = membership_degrees.reduce((a, b) => a + b, 0);
    if (sum_degrees > 0) {
        membership_degrees = membership_degrees.map(d => d / sum_degrees);
    }
    
    const assessment_result = [...membership_degrees];
    
    return { membership_degrees, assessment_result };
}

export interface HealthAssessmentInput {
    gearboxOilTemp: number;
    gearboxInputShaftTemp: number;
    gearboxOutputShaftTemp: number;
    generatorBearingATemp: number;
    generatorBearingBTemp: number;
    inverterIgbtTemp: number;
    hydraulicPressure: number;
    yawBrakePressure: number;
}

export interface HealthAssessmentOutput {
    degradation_data: number[];
    overall_degradation: number;
    membership_degrees: number[];
    assessment_result: number[];
    health_index: number;
    health_status_assessment: { status: string, probability: number }[];
    final_health_status: string;
    health_level : string; // added,differ from  AGC_exported.m  
}



function getHealthLevel(healthIndex: number): string {
    let health_level ='严重';
    
    if (healthIndex >= 85)
        health_level = '优秀';
    else if (healthIndex >= 70)
        health_level = '良好';
    else if (healthIndex >= 50)
        health_level = '一般';
    else if (healthIndex >= 30)
        health_level = '注意';
    else
        health_level = '严重';

    return health_level;                  
}
/**
 * Main function for health assessment.
 * @param inputData The monitored data from the UI.
 * @returns The health assessment results.
 */
export function performHealthAssessment(inputData: HealthAssessmentInput): HealthAssessmentOutput {
    // 1. Indicator definitions and normal ranges
    // % 1. 指标定义与正常范围
    const indicator_names = [
        '齿轮箱入口油温(℃)',
        '齿轮箱输入轴轴温(℃)',
        '齿轮箱输出轴轴温(℃)',
        '发电机轴承A温度(℃)',
        '发电机轴承B温度(℃)',
        '变频器IGBT温度(℃)',
        '液压系统主油路压力(bar)',
        '偏航刹车压力(bar)'
    ];

    // % 指标正常范围
    const normal_ranges: [number, number][] = [
        [30, 60],   // 入口油温
        [45, 75],   // 输入轴
        [40, 70],   // 输出轴
        [15, 45],   // A轴承
        [25, 55],   // B轴承
        [10, 50],   // IGBT
        [150, 160], // 液压油路
        [120, 160]  // 偏航刹车
    ];

    // 2. Get monitoring data from input object
    const manual_data = [
        inputData.gearboxOilTemp,
        inputData.gearboxInputShaftTemp,
        inputData.gearboxOutputShaftTemp,
        inputData.generatorBearingATemp,
        inputData.generatorBearingBTemp,
        inputData.inverterIgbtTemp,
        inputData.hydraulicPressure,
        inputData.yawBrakePressure
    ];

    // 3. Calculate degradation
    // % 3. 计算劣化度
    const degradation_data = manual_data.map((data, i) => calculateDegradation(data, normal_ranges[i]));
    const overall_degradation = mean(degradation_data);

    // 4. Health status definition and cloud model parameters
    const health_status = ['健康', '亚健康', '故障前期', '故障'];
    // % 云模型参数（Ex, En, He）
    const cloud_params: CloudParams[] = [
        { Ex: 0.10, En: 0.05, He: 0.01 },   // 健康
        { Ex: 0.35, En: 0.10, He: 0.03 },   // 亚健康
        { Ex: 0.65, En: 0.12, He: 0.05 },   // 故障前期
        { Ex: 0.85, En: 0.08, He: 0.03 }    // 故障
    ];

    // 5. Comprehensive cloud model assessment
    // % 5. 云模型综合评估
    const { membership_degrees, assessment_result } = cloudAssessment(degradation_data, cloud_params);

    // 6. Calculate health index
    // % 6. 健康指数计算
    const health_index = assessment_result[0] * 100 +
                         assessment_result[1] * 70 +
                         assessment_result[2] * 40 +
                         assessment_result[3] * 10;

    // 7. Determine final health status
    const health_status_assessment = health_status.map((status, i) => ({
        status: status,
        probability: assessment_result[i]
    }));

    // Find the status with the highest probability
    let maxProb = -1;
    let final_health_status = '未知';
    health_status_assessment.forEach(item => {
        if (item.probability > maxProb) {
            maxProb = item.probability;
            final_health_status = item.status;
        }
    });

    let health_level = getHealthLevel(health_index);

    return {
        degradation_data,
        overall_degradation,
        membership_degrees,
        assessment_result,
        health_index,
        health_status_assessment,
        final_health_status,
        health_level  
    };
}

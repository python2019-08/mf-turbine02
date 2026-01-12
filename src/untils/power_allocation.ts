interface UnitHealth {
  label: string;
  value: string;
  status: boolean;
}

interface RegulationEfficiencyIndex {
  label: string;
  value: string;
}

export interface AllocationResult {
  p_allocated_optimized: number[];
  p_rated: number[];
  p_current: number[];
  priority_indices: number[];
  secondary_indices: number[];
  restricted_indices: number[];
  w_i_original: number[];
  w_i_normalized: number[];
  e_i_original: number[];
  e_i_normalized: number[];
  total_power: number;
  power_error: number;
  total_cost: number;
  total_penalty: number;
  optimization_info: any;
  clustering_results: any;
}

// %% 功率分配计算函数（包含聚类）
function calculate_power_allocation(
  p_cmd_total: number,
  W_i_input: number[],
  E_i_input: number[]
): AllocationResult 
{
    // %% 第一步：输入风电场与机组基础数据
    const N = 10; // % 机组数量

    // % 从表格中提取的数据
    const p_rated_input = [2000, 2000, 2000, 2000, 2000, 2000, 2000, 2000, 2000, 2000]; // 额定功率 (kW)
    const p_current_input = [1800, 1500, 1600, 1700, 1900, 1400, 1300, 1200, 1100, 1000];// 当前功率 (kW)
    const S_i = [1289, 1141.11, 997.06, 1213.52, 1221.96, 1393.12, 1360.26, 1310.2, 1217.51, 1054.33]; // 调节容量 (kW)

    //% 使用GUI输入的健康度和调节效能指标（原始数据）
    let W_i : number[] = W_i_input;
    let E_i : number[]= E_i_input;    

    // %% 第二步：执行FCM聚类算法
    console.log('开始FCM聚类计算...');
    
    // % 准备聚类数据
    const X: number[][] = W_i.map((val, index) => [val, E_i[index]]);
    const num_units = X.length;    

    // % FCM参数设置
    const c = 3;          // 聚类数
    const m = 2;          // 模糊权重
    const max_iter = 100; // 最大迭代次数
    const epsilon = 1e-5; // 收敛阈值

    // % 初始化隶属度矩阵 U
    let U: number[][] = Array(c).fill(0).map(() => Array(num_units).fill(0));
    for (let j = 0; j < num_units; j++) {
        let col_sum = 0;
        for (let i = 0; i < c; i++) {
            const rand_val = Math.random();
            U[i][j] = rand_val;
            col_sum += rand_val;
        }
        // Normalize each column to sum to 1
        for (let i = 0; i < c; i++) {
            U[i][j] /= col_sum;
        }
    }

    // % FCM迭代过程
    let V: number[][] = []; // Cluster centers
    let U_old: number[][];

    for (let iter = 0; iter < max_iter; iter++) {
        U_old = U.map(row => [...row]);

        // 1. 计算聚类中心 V
        const U_m: number[][] = U.map(row => row.map(val => Math.pow(val, m)));
        
        const sum_U_m_rows: number[] = U_m.map(row => row.reduce((a, b) => a + b, 0));

        const U_m_X: number[][] = Array(c).fill(0).map(() => Array(X[0].length).fill(0));
        for (let i = 0; i < c; i++) { 
            for (let k = 0; k < X[0].length; k++) { 
                let numerator = 0;
                for (let j = 0; j < num_units; j++) { 
                    numerator += U_m[i][j] * X[j][k];
                }
                U_m_X[i][k] = numerator;
            }
        }

        V = Array(c).fill(0).map(() => Array(X[0].length).fill(0));
        for (let i = 0; i < c; i++) {
            for (let k = 0; k < X[0].length; k++) {
                if (sum_U_m_rows[i] > 0) {
                    V[i][k] = U_m_X[i][k] / sum_U_m_rows[i];
                } else {
                    V[i][k] = 0;
                }
            }
        }
        
        // 2. 更新隶属度矩阵 U
        for (let j = 0; j < num_units; j++) {
            let distances: number[] = Array(c).fill(0);
            for (let i = 0; i < c; i++) {
                let dist_sq = 0;
                for (let k = 0; k < X[0].length; k++) {
                    dist_sq += Math.pow(X[j][k] - V[i][k], 2);
                }
                distances[i] = Math.sqrt(dist_sq);
            }

            for (let i = 0; i < c; i++) {
                let sum_inv_dist = 0;
                for (let k = 0; k < c; k++) {
                    if (distances[k] > 0) {
                        sum_inv_dist += Math.pow(distances[i] / distances[k], 2 / (m - 1));
                    }
                }
                if (sum_inv_dist > 0) {
                    U[i][j] = 1 / sum_inv_dist;
                } else {
                    for(let k=0; k<c; k++) U[k][j] = (k === i) ? 1.0 : 0.0;
                    break;
                }
            }
        }

        // 3. 检查收敛性
        let max_diff = 0;
        for (let i = 0; i < c; i++) {
            for (let j = 0; j < num_units; j++) {
                const diff = Math.abs(U[i][j] - U_old[i][j]);
                if (diff > max_diff) {
                    max_diff = diff;
                }
            }
        }

        if (max_diff < epsilon) {
            console.log(`FCM converged after ${iter + 1} iterations.`);
            break;
        }
    }

    // 获取聚类标签
    const cluster_labels: number[] = Array(num_units).fill(0);
    for (let j = 0; j < num_units; j++) {
        let max_u = -1;
        let label = -1;
        for (let i = 0; i < c; i++) {
            if (U[i][j] > max_u) {
                max_u = U[i][j];
                label = i + 1;
            }
        }
        cluster_labels[j] = label;
    }
    const cluster_names = ['优先类', '次级类', '限制类'];

    // 根据聚类结果分配机组类别
    const priority_indices: number[] = [];
    const secondary_indices: number[] = [];
    const restricted_indices: number[] = [];
    cluster_labels.forEach((label, index) => {
        if (label === 1) priority_indices.push(index + 1);
        else if (label === 2) secondary_indices.push(index + 1);
        else restricted_indices.push(index + 1);
    });

    // 保存聚类结果
    const clustering_results = {
        cluster_labels,
        cluster_centers: V,
        membership_matrix: U,
        cluster_names,
    };

    // 输出聚类结果
    console.log('\n聚类结果:');
    for (let i = 0; i < c; i++) {
        const count = cluster_labels.filter(label => label === i + 1).length;
        const percentage = count / num_units * 100;
        console.log(`${cluster_names[i]}: ${count} 台机组 (${percentage.toFixed(1)}%)`);
    }

    console.log('\n详细聚类结果:');
    for (let i = 0; i < num_units; i++) {
        let max_u = 0;
        for(let j=0; j<c; j++){
            if(U[j][i] > max_u) max_u = U[j][i];
        }
        console.log(`机组 ${i + 1}: 健康度=${W_i[i].toFixed(3)}, 调节效能=${E_i[i].toFixed(3)}, 类别=${cluster_names[cluster_labels[i] - 1]}, 隶属度=${max_u.toFixed(3)}`);
    }

    // %% 第三步：归一化处理健康度和调节效能指标
    const min_W_i = Math.min(...W_i);
    const max_W_i = Math.max(...W_i);
    const W_i_normalized = W_i.map(val => (max_W_i - min_W_i) > 0 ? (val - min_W_i) / (max_W_i - min_W_i) : 0);

    const min_E_i = Math.min(...E_i);
    const max_E_i = Math.max(...E_i);
    const E_i_normalized = E_i.map(val => (max_E_i - min_E_i) > 0 ? (val - min_E_i) / (max_E_i - min_E_i) : 0);

    // 对可调容量进行归一化
    const min_S_i = Math.min(...S_i);
    const max_S_i = Math.max(...S_i);
    const S_i_normalized = S_i.map(val => (max_S_i - min_S_i) > 0 ? (val - min_S_i) / (max_S_i - min_S_i) : 0);

    // %% 第四步：基于AHP的动态权重分配
    const omega_E = 0.230; // 调节效能权重
    const omega_S = 0.122; // 可调容量权重
    const omega_W = 0.648; // 健康状态权重

    // 计算每台机组的动态权重
    const omega_i = W_i_normalized.map((w, i) => omega_E * E_i_normalized[i] + omega_S * S_i_normalized[i] + omega_W * w);

    // 归一化得到最终权重系数
    const sum_omega_i = omega_i.reduce((a, b) => a + b, 0);
    const omega_i_normalized = omega_i.map(val => sum_omega_i > 0 ? val / sum_omega_i : 0);

    // %% 第五步：考虑调节成本和偏差损伤的多目标优化分配
    // ... (This part will be implemented next)

  // This is a placeholder for the actual power allocation calculation.
  // The logic from the MATLAB 'calculate_power_allocation' function needs to be implemented here.
  // Placeholder return value
  return {
    p_allocated_optimized: new Array(10).fill(p_cmd_total / 10),
    p_rated: p_rated_input,
    p_current: p_current_input,
    priority_indices: priority_indices,
    secondary_indices: secondary_indices,
    restricted_indices: restricted_indices,
    w_i_original: W_i_input,
    w_i_normalized: W_i_normalized,
    e_i_original: E_i_input,
    e_i_normalized: E_i_normalized,
    total_power: p_cmd_total,
    power_error: 0,
    total_cost: 100,
    total_penalty: 0,
    optimization_info: {},
    clustering_results: clustering_results,
  };
}

export function power_allocation(
  command_totalPower: string,
  unitHealth: UnitHealth[],
  regulationEfficiencyIndex: RegulationEfficiencyIndex[]
): AllocationResult | null 
{
  try {
    const p_cmd_total = parseFloat(command_totalPower);
    if (isNaN(p_cmd_total) || p_cmd_total <= 0) {
      alert('请输入有效的指令功率值');
      return null;
    }

    const w_i_input = unitHealth.map(item => parseFloat(item.value));
    if (w_i_input.length !== 10 || w_i_input.some(isNaN) || w_i_input.some(v => v < 0)) {
      alert('请输入10个非负的健康度值');
      return null;
    }

    const e_i_input = regulationEfficiencyIndex.map(item => parseFloat(item.value));
    if (e_i_input.length !== 10 || e_i_input.some(isNaN) || e_i_input.some(v => v < 0)) {
      alert('请输入10个非负的调节效能值');
      return null;
    }

    // The actual calculation logic will be in 'calculate_power_allocation'
    const results = calculate_power_allocation(p_cmd_total, w_i_input, e_i_input);

    return results;
  } catch (error) {
    if (error instanceof Error) {
      alert(`运行错误: ${error.message}`);
    } else {
      alert('An unknown error occurred.');
    }
    return null;
  }
}
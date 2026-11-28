function [motion_metrics] = analyzeMotion(disp_x, disp_y, frame_rate, config)
    %ANALYZEMOTION Compute motion-based metrics
    %
    % USAGE:
    %   motion_metrics = analyzeMotion(disp_x, disp_y, frame_rate, config)
    %
    % OUTPUTS:
    %   motion_metrics - Structure containing:
    %       .total_displacement - Cumulative motion
    %       .mean_velocity      - Average motion per frame
    %       .max_velocity       - Peak velocity
    %       .entropy            - Approximate entropy (motion regularity)
    %       .acceleration       - Frame-to-frame velocity changes
    
    % Total displacement
    total_disp = sqrt(disp_x.^2 + disp_y.^2);
    motion_metrics.total_displacement = sum(total_disp);
    
    % Velocity (pixels per second)
    velocity = total_disp * frame_rate;
    motion_metrics.mean_velocity = mean(velocity);
    motion_metrics.max_velocity = max(velocity);
    motion_metrics.velocity = velocity;
    
    % Acceleration
    acceleration = diff(velocity);
    motion_metrics.acceleration = acceleration;
    motion_metrics.mean_acceleration = mean(abs(acceleration));
    
    % Motion entropy (approximate entropy of velocity trace)
    % Rough measure: 0 = perfectly periodic, 1 = random
    motion_metrics.entropy = approximateEntropy(velocity, 2);
    
    % Fraction of time with significant motion
    is_moving = total_disp > config.motion.min_motion_threshold;
    motion_metrics.fraction_moving = sum(is_moving) / length(is_moving);
    
    % Intermittency (bursts of motion)
    motion_metrics.n_motion_bouts = sum(diff([0; is_moving; 0]) == 1);
end

function ap_ent = approximateEntropy(signal, lag)
    %APPROXIMATEENTROPY Compute approximate entropy
    signal = signal(:);
    n = length(signal);
    
    % Normalize to [0, 1]
    signal_norm = (signal - min(signal)) / (max(signal) - min(signal) + eps);
    
    % Count pattern matches at lag m
    patterns_m = zeros(n - lag + 1, lag);
    for idx = 1:lag
        patterns_m(:, idx) = signal_norm(idx:n-lag+idx);
    end
    
    % Count matches for lag m+1
    patterns_m1 = zeros(n - lag, lag + 1);
    for idx = 1:(lag + 1)
        patterns_m1(:, idx) = signal_norm(idx:n-lag+idx);
    end
    
    % Compute entropy (simplified)
    C_m = sum(pdist(patterns_m, 'euclidean') < 0.2) / size(patterns_m, 1);
    C_m1 = sum(pdist(patterns_m1, 'euclidean') < 0.2) / size(patterns_m1, 1);
    
    ap_ent = max(0, min(1, -log((C_m1 + eps) / (C_m + eps))));
end
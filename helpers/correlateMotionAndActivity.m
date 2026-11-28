function [correlation_metrics] = correlateMotionAndActivity(...
    deltaf_f, disp_x, disp_y, events, frame_rate, config)
    %CORRELATEMOTIONANDACTIVITY Cross-correlation analysis
    %
    % USAGE:
    %   corr_metrics = correlateMotionAndActivity(...)
    
    total_motion = sqrt(disp_x.^2 + disp_y.^2);
    
    % Normalize both signals
    deltaf_f_norm = (deltaf_f - mean(deltaf_f)) / std(deltaf_f);
    motion_norm = (total_motion - mean(total_motion)) / std(total_motion);
    
    % Pearson correlation
    [r_fluor_motion, p_fluor_motion] = corr(deltaf_f_norm, motion_norm);
    
    % Cross-correlation with lags
    [xcorr_vals, lags] = xcorr(deltaf_f_norm, motion_norm, ...
        config.correlation.max_lag_frames, 'normalized');
    
    [max_xcorr, max_lag_idx] = max(xcorr_vals);
    max_corr_lag_frames = lags(max_lag_idx);
    max_corr_lag_sec = max_corr_lag_frames / frame_rate;
    
    % Analyze events relative to motion
    n_events_with_motion = 0;
    for event_idx = 1:length(events)
        event_start = events{event_idx}(1);
        motion_window = max(1, event_start - 30):event_start - 1;
        
        if mean(total_motion(motion_window)) > mean(total_motion)
            n_events_with_motion = n_events_with_motion + 1;
        end
    end
    
    % Compile output
    correlation_metrics.r_fluor_motion = r_fluor_motion;
    correlation_metrics.p_fluor_motion = p_fluor_motion;
    correlation_metrics.xcorr_vals = xcorr_vals;
    correlation_metrics.xcorr_lags = lags / frame_rate;  % Convert to seconds
    correlation_metrics.max_corr = max_xcorr;
    correlation_metrics.max_corr_lag_sec = max_corr_lag_sec;
    correlation_metrics.events_with_preceding_motion = ...
        n_events_with_motion / length(events);
end
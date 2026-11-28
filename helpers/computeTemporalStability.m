function [temporal_metrics] = computeTemporalStability(...
    video_initial, video_corrected, quality_metrics, config)
    %COMPUTETEMPORALSTABILITY Assess temporal consistency metrics
    %
    % USAGE:
    %   temp = computeTemporalStability(vid_init, vid_corr, qual, config)
    
    n_frames = size(video_initial, 3);
    
    % Temporal variance (frame-to-frame change)
    frame_diff_initial = zeros(n_frames - 1, 1);
    frame_diff_corrected = zeros(n_frames - 1, 1);
    
    for frame_idx = 2:n_frames
        frame_diff_initial(frame_idx - 1) = ...
            mean(abs(double(video_initial(:, :, frame_idx)) - ...
                     double(video_initial(:, :, frame_idx - 1))), 'all');
        
        frame_diff_corrected(frame_idx - 1) = ...
            mean(abs(double(video_corrected(:, :, frame_idx)) - ...
                     double(video_corrected(:, :, frame_idx - 1))), 'all');
    end
    
    % Temporal standard deviations
    temporal_metrics.temporal_std_initial = std(frame_diff_initial);
    temporal_metrics.temporal_std_corrected = std(frame_diff_corrected);
    
    % Per-frame temporal variance
    temporal_metrics.frame_diff_initial = frame_diff_initial;
    temporal_metrics.frame_diff_corrected = frame_diff_corrected;
    
    % Quality metric temporal stability
    temporal_metrics.sharpness_std_initial = std(quality_metrics.sharpness_initial);
    temporal_metrics.sharpness_std_corrected = std(quality_metrics.sharpness_corrected);
    
    temporal_metrics.entropy_std_initial = std(quality_metrics.entropy_initial);
    temporal_metrics.entropy_std_corrected = std(quality_metrics.entropy_corrected);
    
    % Compute drift (cumulative change)
    temporal_metrics.drift_initial = cumsum(frame_diff_initial);
    temporal_metrics.drift_corrected = cumsum(frame_diff_corrected);
    
    temporal_metrics.total_drift_initial = temporal_metrics.drift_initial(end);
    temporal_metrics.total_drift_corrected = temporal_metrics.drift_corrected(end);
end
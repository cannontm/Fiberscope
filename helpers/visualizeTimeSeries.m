function fig = visualizeTimeSeries(fluor_metrics, disp_x, disp_y, events, frame_rate)
    %VISUALIZETIMESERIES Comprehensive time series visualization
    
    fig = figure('Name', 'Time Series Analysis', 'Position', [100, 100, 1400, 900]);
    
    time_sec = (1:length(fluor_metrics.deltaf_f)) / frame_rate;
    total_motion = sqrt(disp_x.^2 + disp_y.^2);
    
    % Subplot 1: Fluorescence
    subplot(3,1,1)
    plot(time_sec, fluor_metrics.deltaf_f, 'b', 'LineWidth', 1.5)
    hold on
    
    % Mark events
    for event_idx = 1:min(length(events), 100)  % Limit for clarity
        event_time = events{event_idx}(1) / frame_rate;
        ymax = max(fluor_metrics.deltaf_f);
        plot([event_time, event_time], [0, ymax], 'r--', 'Alpha', 0.3)
    end
    
    ylabel('ΔF/F')
    title('GCaMP Fluorescence & Calcium Events')
    grid on
    
    % Subplot 2: Motion
    subplot(3,1,2)
    plot(time_sec, total_motion, 'Color', [0.3, 0.3, 0.9], 'LineWidth', 1)
    ylabel('Motion (pixels)')
    grid on
    
    % Subplot 3: Motion velocity
    subplot(3,1,3)
    velocity = total_motion * frame_rate;
    plot(time_sec, velocity, 'Color', [0.9, 0.3, 0.3], 'LineWidth', 1)
    xlabel('Time (seconds)')
    ylabel('Velocity (px/sec)')
    grid on
end
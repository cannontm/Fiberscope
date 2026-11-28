function fig = visualizeTemporalStability(temporal_metrics, config)
    %VISUALIZETEMPORALSTABILITY Compare temporal stability metrics
    
    fig = figure('Name', 'Temporal Stability', 'Position', [100, 100, 1200, 800]);
    
    frames = 1:length(temporal_metrics.frame_diff_initial);
    
    % Frame-to-frame differences
    subplot(2,2,1)
    plot(frames, temporal_metrics.frame_diff_initial, 'Color', [0.8, 0.3, 0.3], 'LineWidth', 1)
    hold on
    plot(frames, temporal_metrics.frame_diff_corrected, 'Color', [0.3, 0.3, 0.8], 'LineWidth', 1)
    xlabel('Frame')
    ylabel('Frame-to-frame difference (mean absolute)')
    title('Temporal Noise Level')
    legend('Initial', 'Corrected')
    grid on
    
    % Cumulative drift
    subplot(2,2,2)
    plot(frames, temporal_metrics.drift_initial, 'Color', [0.8, 0.3, 0.3], ...
        'LineWidth', 1.5, 'DisplayName', sprintf('Initial (total: %.1f)', ...
        temporal_metrics.total_drift_initial))
    hold on
    plot(frames, temporal_metrics.drift_corrected, 'Color', [0.3, 0.3, 0.8], ...
        'LineWidth', 1.5, 'DisplayName', sprintf('Corrected (total: %.1f)', ...
        temporal_metrics.total_drift_corrected))
    xlabel('Frame')
    ylabel('Cumulative Change')
    title('Drift Accumulation')
    legend
    grid on
    
    % Metric stability (std of sharpness over time)
    subplot(2,2,3)
    ax = axes;
    
    bars_x = categorical({'Sharpness', 'Entropy'});
    bars_data = [temporal_metrics.sharpness_std_initial, temporal_metrics.entropy_std_initial; ...
                 temporal_metrics.sharpness_std_corrected, temporal_metrics.entropy_std_corrected];
    
    b = bar(bars_x, bars_data);
    b(1).FaceColor = [0.8, 0.3, 0.3];
    b(2).FaceColor = [0.3, 0.3, 0.8];
    ylabel('Temporal Std Dev')
    title('Metric Stability')
    legend('Initial', 'Corrected')
    
    % Summary statistics
    subplot(2,2,4)
    axis off
    
    stats_text = sprintf([
        'TEMPORAL STABILITY METRICS\n\n'
        'Frame-to-Frame Motion:\n'
        '  Initial std:    %.4f\n'
        '  Corrected std:  %.4f\n'
        '  Improvement:    %.1f%%\n\n'
        'Total Drift:\n'
        '  Initial:    %.1f a.u.\n'
        '  Corrected:  %.1f a.u.\n'
        '  Reduction:  %.1f%%\n\n'
        'Quality Metric Stability:\n'
        '  Sharpness std (init):  %.4f\n'
        '  Sharpness std (corr):  %.4f\n'
        '  Entropy std (init):    %.4f\n'
        '  Entropy std (corr):    %.4f'
    ], ...
        temporal_metrics.temporal_std_initial, ...
        temporal_metrics.temporal_std_corrected, ...
        100 * (1 - temporal_metrics.temporal_std_corrected / temporal_metrics.temporal_std_initial), ...
        temporal_metrics.total_drift_initial, ...
        temporal_metrics.total_drift_corrected, ...
        100 * (1 - temporal_metrics.total_drift_corrected / temporal_metrics.total_drift_initial), ...
        temporal_metrics.sharpness_std_initial, ...
        temporal_metrics.sharpness_std_corrected, ...
        temporal_metrics.entropy_std_initial, ...
        temporal_metrics.entropy_std_corrected);
    
    text(0.1, 0.5, stats_text, 'FontSize', 10, 'FontName', 'Monospaced', ...
        'VerticalAlignment', 'middle')
end
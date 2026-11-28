function fig = visualizeCorrelations(correlation_metrics)
    %VISUALIZECORRELATIONS Cross-correlation analysis plots
    
    fig = figure('Name', 'Motion-Activity Correlation', 'Position', [100, 100, 1200, 500]);
    
    % Cross-correlation function
    subplot(1,2,1)
    plot(correlation_metrics.xcorr_lags, correlation_metrics.xcorr_vals, ...
        'LineWidth', 1.5, 'Color', [0.2, 0.2, 0.8])
    xlabel('Time Lag (seconds)')
    ylabel('Normalized Cross-Correlation')
    title(sprintf('Max correlation: r = %.3f', correlation_metrics.max_corr))
    grid on
    xline(correlation_metrics.max_corr_lag_sec, 'r--', 'LineWidth', 2)
    
    % Summary text
    subplot(1,2,2)
    axis off
    summary_text = sprintf([
        'Motion-Fluorescence Correlation\n\n'
        'Pearson r: %.3f (p = %.1e)\n'
        'Max correlation lag: %.2f sec\n'
        'Events preceded by motion: %.1f%%'
    ], ...
        correlation_metrics.r_fluor_motion, ...
        correlation_metrics.p_fluor_motion, ...
        correlation_metrics.max_corr_lag_sec, ...
        100 * correlation_metrics.events_with_preceding_motion);
    
    text(0.1, 0.5, summary_text, 'FontSize', 14, 'FontName', 'Monospaced', ...
        'VerticalAlignment', 'middle')
end
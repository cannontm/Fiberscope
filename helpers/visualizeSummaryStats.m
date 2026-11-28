function fig = visualizeSummaryStats(metrics)
    %VISUALIZESUMMARYSTATS Dashboard of key metrics
    
    fig = figure('Name', 'Summary Statistics', 'Position', [100, 100, 1000, 800]);
    
    % Layout: 3x3 grid
    positions = [
        0.1, 0.65, 0.25, 0.25;   % 1
        0.4, 0.65, 0.25, 0.25;   % 2
        0.7, 0.65, 0.25, 0.25;   % 3
        0.1, 0.35, 0.25, 0.25;   % 4
        0.4, 0.35, 0.25, 0.25;   % 5
        0.7, 0.35, 0.25, 0.25;   % 6
        0.1, 0.05, 0.8, 0.25;    % 7 (wide)
    ];
    
    metric_titles = {
        'Events Detected',
        'Mean ΔF/F',
        'SNR',
        'Mean Velocity',
        'Motion Entropy',
        'Dominant Freq (Motion)',
        'Key Metrics Summary'
    };
    
    metric_values = {
        sprintf('%d', metrics.events.n_events),
        sprintf('%.3f', mean(metrics.fluor.deltaf_f)),
        sprintf('%.1f', metrics.fluor.snr),
        sprintf('%.1f px/s', metrics.motion.mean_velocity),
        sprintf('%.2f', metrics.motion.entropy),
        sprintf('%.2f Hz', metrics.spectral.motion_dominant_freq),
        ''
    };
    
    % Plot first 6 metrics as simple text boxes
    for idx = 1:6
        ax = axes('Position', positions(idx, :));
        axis off
        text(0.5, 0.6, metric_values{idx}, 'HorizontalAlignment', 'center', ...
            'FontSize', 20, 'FontWeight', 'bold')
        text(0.5, 0.2, metric_titles{idx}, 'HorizontalAlignment', 'center', ...
            'FontSize', 11)
    end
    
    % Summary text box
    ax7 = axes('Position', positions(7, :));
    axis off
    
    summary_text = sprintf([
        'ANALYSIS SUMMARY\n'
        '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n'
        'Fluorescence:  Mean ΔF/F = %.3f ± %.3f,  SNR = %.1f\n'
        'Events:  %d transients detected,  Avg duration = %.1f frames\n'
        'Motion:  Total displacement = %.0f px,  Max velocity = %.1f px/sec\n'
        'Correlation:  r(fluor, motion) = %.3f,  Lag at max = %.2f sec\n'
        'Spectral:  Motion power in slow band (0.1-2 Hz) = %.2f'
    ], ...
        mean(metrics.fluor.deltaf_f), std(metrics.fluor.deltaf_f), ...
        metrics.fluor.snr, ...
        metrics.events.n_events, mean(metrics.events.duration_frames), ...
        metrics.motion.total_displacement, metrics.motion.max_velocity, ...
        metrics.correlation.r_fluor_motion, metrics.correlation.max_corr_lag_sec, ...
        metrics.spectral.power_slow_band);
    
    text(0.05, 0.5, summary_text, 'FontSize', 10, 'FontName', 'Monospaced', ...
        'VerticalAlignment', 'middle')
end
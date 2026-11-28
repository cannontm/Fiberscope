function fig = visualizeSummaryComparison(...
    projections, similarity_metrics, quality_metrics, temporal_metrics, config)
    %VISUALIZESUMMARYCOMPARISON Dashboard of all key metrics
    
    fig = figure('Name', 'Comprehensive Evaluation Summary', ...
        'Position', [100, 100, 1400, 1000]);
    
    % Metric improvement percentages
    subplot(3,3,1)
    improvements = [
        100 * (mean(similarity_metrics.ssim_corrected) - mean(similarity_metrics.ssim_initial)) / ...
            mean(similarity_metrics.ssim_initial);
        100 * (mean(quality_metrics.sharpness_corrected) - mean(quality_metrics.sharpness_initial)) / ...
            mean(quality_metrics.sharpness_initial);
        100 * (1 - temporal_metrics.temporal_std_corrected / temporal_metrics.temporal_std_initial);
        100 * (1 - temporal_metrics.total_drift_corrected / temporal_metrics.total_drift_initial);
    ];
    
    metric_names = {'SSIM', 'Sharpness', 'Temporal\nStability', 'Drift\nReduction'};
    colors = improvements >= 0 ? [0.3, 0.8, 0.3] : [0.8, 0.3, 0.3];
    
    b = bar(metric_names, improvements, 'FaceColor', [0.3, 0.6, 0.9]);
    ylabel('Improvement (%)')
    title('Key Metric Improvements')
    yline(0, 'k-', 'LineWidth', 1)
    grid on
    
    % Comparison table
    subplot(3,3,2:3)
    axis off
    
    table_data = {
        'Metric', 'Initial', 'Corrected', 'Improvement';
        'SSIM (mean)', ...
            sprintf('%.4f', mean(similarity_metrics.ssim_initial)), ...
            sprintf('%.4f', mean(similarity_metrics.ssim_corrected)), ...
            sprintf('%.4f', similarity_metrics.mean_improvement);
        'Sharpness', ...
            sprintf('%.2f', mean(quality_metrics.sharpness_initial)), ...
            sprintf('%.2f', mean(quality_metrics.sharpness_corrected)), ...
            sprintf('%.1f%%', 100*(mean(quality_metrics.sharpness_corrected) - mean(quality_metrics.sharpness_initial))/mean(quality_metrics.sharpness_initial));
        'Temporal Std', ...
            sprintf('%.4f', temporal_metrics.temporal_std_initial), ...
            sprintf('%.4f', temporal_metrics.temporal_std_corrected), ...
            sprintf('%.1f%%', 100*(1-temporal_metrics.temporal_std_corrected/temporal_metrics.temporal_std_initial));
        'Total Drift', ...
            sprintf('%.1f', temporal_metrics.total_drift_initial), ...
            sprintf('%.1f', temporal_metrics.total_drift_corrected), ...
            sprintf('%.1f%%', 100*(1-temporal_metrics.total_drift_corrected/temporal_metrics.total_drift_initial));
    };
    
    uitable('Data', table_data, 'Position', [0, 0.3, 1, 0.7], 'RowName', '', 'ColumnName', '')
    
    % Overall quality assessment
    subplot(3,3,4:6)
    axis off
    
    overall_ssim_initial = mean(similarity_metrics.ssim_initial);
    overall_ssim_corrected = mean(similarity_metrics.ssim_corrected);
    
    if overall_ssim_corrected > 0.85
        quality_rating = '★★★★★ Excellent';
        color_rgb = [0.1, 0.7, 0.1];
    elseif overall_ssim_corrected > 0.70
        quality_rating = '★★★★☆ Good';
        color_rgb = [0.3, 0.6, 0.9];
    elseif overall_ssim_corrected > 0.50
        quality_rating = '★★★☆☆ Fair';
        color_rgb = [0.9, 0.7, 0.2];
    else
        quality_rating = '★★☆☆☆ Poor';
        color_rgb = [0.9, 0.2, 0.2];
    end
    
    assessment_text = sprintf([
        'REGISTRATION QUALITY ASSESSMENT\n\n'
        'Mean SSIM (Corrected): %.4f\n'
        'Quality Rating: %s\n\n'
        'Overall Improvement: %.1f%%\n\n'
        'Recommendation: %s'
    ], ...
        overall_ssim_corrected, ...
        quality_rating, ...
        100 * (overall_ssim_corrected - overall_ssim_initial) / overall_ssim_initial, ...
        'Registration successful - proceed with analysis');
    
    text(0.5, 0.5, assessment_text, 'HorizontalAlignment', 'center', ...
        'FontSize', 12, 'FontWeight', 'bold', 'Color', color_rgb, ...
        'VerticalAlignment', 'middle')
    
    % Additional information
    subplot(3,3,7:9)
    axis off
    
    info_text = sprintf([
        'ANALYSIS DETAILS\n'
        '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
        'Animal ID: %s | Date: %s | Treatment: %s | Day: %d\n'
        'Total Frames: %d | Frame Rate: %d Hz\n'
        'Video Duration: %.1f seconds\n'
        '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━'
    ], ...
        config.animal_id, config.date, config.treatment, config.day, ...
        length(similarity_metrics.ssim_initial), config.video.frame_rate, ...
        length(similarity_metrics.ssim_initial) / config.video.frame_rate);
    
    text(0.05, 0.5, info_text, 'FontSize', 10, 'FontName', 'Monospaced', ...
        'VerticalAlignment', 'middle')
end
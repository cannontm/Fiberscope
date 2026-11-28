function fig = visualizeFrameSimilarity(similarity_metrics, config)
    %VISUALIZEFRAMESIMILARITY Plot SSIM improvements
    
    fig = figure('Name', 'Frame Similarity Analysis', 'Position', [100, 100, 1200, 700]);
    
    n_frames = length(similarity_metrics.ssim_initial);
    frames = 1:n_frames;
    
    % Time series of SSIM
    subplot(2,2,1)
    plot(frames, similarity_metrics.ssim_initial, 'Color', [0.8, 0.3, 0.3], ...
        'LineWidth', 1.5, 'DisplayName', 'Initial')
    hold on
    plot(frames, similarity_metrics.ssim_corrected, 'Color', [0.3, 0.3, 0.8], ...
        'LineWidth', 1.5, 'DisplayName', 'Corrected')
    xlabel('Frame')
    ylabel('SSIM (to mean)')
    title('Frame-to-Mean Similarity Over Time')
    legend
    grid on
    
    % Distribution of SSIM
    subplot(2,2,2)
    histogram(similarity_metrics.ssim_initial, 50, 'FaceAlpha', 0.6, 'DisplayName', 'Initial')
    hold on
    histogram(similarity_metrics.ssim_corrected, 50, 'FaceAlpha', 0.6, 'DisplayName', 'Corrected')
    xlabel('SSIM')
    ylabel('Frequency')
    title('SSIM Distribution')
    legend
    
    % SSIM improvement scatter
    subplot(2,2,3)
    scatter(frames, similarity_metrics.ssim_improvement, 10, 'k', 'o', 'filled', 'Alpha', 0.5)
    hold on
    yline(mean(similarity_metrics.ssim_improvement), 'r--', 'LineWidth', 2, ...
        sprintf('Mean: %.4f', mean(similarity_metrics.ssim_improvement)))
    xlabel('Frame')
    ylabel('SSIM Improvement')
    title('Per-Frame Improvement')
    grid on
    
    % Statistics box
    subplot(2,2,4)
    axis off
    
    stats_text = sprintf([
        'STRUCTURAL SIMILARITY INDEX (SSIM)\n\n'
        'Initial:\n'
        '  Mean:  %.4f\n'
        '  Std:   %.4f\n'
        '  Min:   %.4f\n'
        '  Max:   %.4f\n\n'
        'Corrected:\n'
        '  Mean:  %.4f\n'
        '  Std:   %.4f\n'
        '  Min:   %.4f\n'
        '  Max:   %.4f\n\n'
        'Improvement:\n'
        '  Mean:  %.4f (%.1f%%)\n'
        '  Std:   %.4f'
    ], ...
        mean(similarity_metrics.ssim_initial), std(similarity_metrics.ssim_initial), ...
        min(similarity_metrics.ssim_initial), max(similarity_metrics.ssim_initial), ...
        mean(similarity_metrics.ssim_corrected), std(similarity_metrics.ssim_corrected), ...
        min(similarity_metrics.ssim_corrected), max(similarity_metrics.ssim_corrected), ...
        similarity_metrics.mean_improvement, ...
        100 * similarity_metrics.mean_improvement / mean(similarity_metrics.ssim_initial), ...
        similarity_metrics.std_improvement);
    
    text(0.1, 0.5, stats_text, 'FontSize', 11, 'FontName', 'Monospaced', ...
        'VerticalAlignment', 'middle')
end
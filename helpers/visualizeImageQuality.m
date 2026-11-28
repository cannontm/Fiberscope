function fig = visualizeImageQuality(quality_metrics, config)
    %VISUALIZEIMAGEQUALITY Compare image quality metrics
    
    fig = figure('Name', 'Image Quality Metrics', 'Position', [100, 100, 1400, 900]);
    
    n_frames = length(quality_metrics.sharpness_initial);
    frames = 1:n_frames;
    
    % Sharpness comparison
    subplot(2,3,1)
    plot(frames, quality_metrics.sharpness_initial, 'Color', [0.8, 0.3, 0.3], 'LineWidth', 1)
    hold on
    plot(frames, quality_metrics.sharpness_corrected, 'Color', [0.3, 0.3, 0.8], 'LineWidth', 1)
    xlabel('Frame')
    ylabel('Sharpness (Laplacian Variance)')
    title('Image Sharpness')
    legend('Initial', 'Corrected')
    grid on
    
    % Entropy comparison
    subplot(2,3,2)
    plot(frames, quality_metrics.entropy_initial, 'Color', [0.8, 0.3, 0.3], 'LineWidth', 1)
    hold on
    plot(frames, quality_metrics.entropy_corrected, 'Color', [0.3, 0.3, 0.8], 'LineWidth', 1)
    xlabel('Frame')
    ylabel('Shannon Entropy')
    title('Information Content')
    legend('Initial', 'Corrected')
    grid on
    
    % Contrast comparison
    subplot(2,3,3)
    plot(frames, quality_metrics.contrast_initial, 'Color', [0.8, 0.3, 0.3], 'LineWidth', 1)
    hold on
    plot(frames, quality_metrics.contrast_corrected, 'Color', [0.3, 0.3, 0.8], 'LineWidth', 1)
    xlabel('Frame')
    ylabel('Pixel Std Dev')
    title('Image Contrast')
    legend('Initial', 'Corrected')
    grid on
    
    % Sharpness distribution
    subplot(2,3,4)
    boxplot([quality_metrics.sharpness_initial, quality_metrics.sharpness_corrected], ...
        'Labels', {'Initial', 'Corrected'})
    ylabel('Sharpness')
    title('Sharpness Distribution')
    grid on
    
    % Entropy distribution
    subplot(2,3,5)
    boxplot([quality_metrics.entropy_initial, quality_metrics.entropy_corrected], ...
        'Labels', {'Initial', 'Corrected'})
    ylabel('Entropy')
    title('Entropy Distribution')
    grid on
    
    % Contrast distribution
    subplot(2,3,6)
    boxplot([quality_metrics.contrast_initial, quality_metrics.contrast_corrected], ...
        'Labels', {'Initial', 'Corrected'})
    ylabel('Contrast')
    title('Contrast Distribution')
    grid on
end
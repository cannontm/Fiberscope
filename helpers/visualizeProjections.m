function fig = visualizeProjections(projections, config)
    %VISUALIZEPROJECTECTIONS Compare spatial projections before/after
    
    fig = figure('Name', 'Spatial Projections', 'Position', [100, 100, 1400, 900]);
    
    % Set common colorscale
    color_lims_max = [min(min(projections.max_initial), min(projections.max_corrected)), ...
                      max(max(projections.max_initial), max(projections.max_corrected))];
    color_lims_mean = [min(min(projections.mean_initial), min(projections.mean_corrected)), ...
                       max(max(projections.mean_initial), max(projections.mean_corrected))];
    
    % Maximum projections
    subplot(2,3,1), imagesc(projections.max_initial, color_lims_max)
    title('Maximum Projection (Initial)')
    colorbar
    axis image
    
    subplot(2,3,2), imagesc(projections.max_corrected, color_lims_max)
    title('Maximum Projection (Corrected)')
    colorbar
    axis image
    
    subplot(2,3,3), imagesc(abs(double(projections.max_initial) - double(projections.max_corrected)))
    title('Difference (Absolute)')
    colorbar
    axis image
    
    % Mean projections
    subplot(2,3,4), imagesc(projections.mean_initial, color_lims_mean)
    title('Mean Projection (Initial)')
    colorbar
    axis image
    
    subplot(2,3,5), imagesc(projections.mean_corrected, color_lims_mean)
    title('Mean Projection (Corrected)')
    colorbar
    axis image
    
    subplot(2,3,6), imagesc(abs(double(projections.mean_initial) - double(projections.mean_corrected)))
    title('Difference (Absolute)')
    colorbar
    axis image
end
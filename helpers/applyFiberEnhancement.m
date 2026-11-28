function fiber_enhanced = applyFiberEnhancement(frames, config)
    %APPLYFIBERENHANCEMENT Apply Frangi vesselness filter + masking
    %
    % USAGE:
    %   fiber_enhanced = applyFiberEnhancement(frames, config)
    %
    % DESCRIPTION:
    %   Enhances fiber/vessel structures in each frame using:
    %   - Wiener filter (reduce noise)
    %   - Frangi vesselness (structural enhancement)
    %   - Circular masking (suppress edge artifacts)
    
    n_frames = size(frames, 3);
    fiber_enhanced = zeros(size(frames), 'single');
    
    % Circular mask to suppress frame edges
    center = [size(frames, 1)/2, size(frames, 2)/2];
    sigma = 3e6;
    [row_grid, col_grid] = ndgrid(1:size(frames, 1), 1:size(frames, 2));
    exp_val = ((row_grid - center(1)).^2 + (col_grid - center(2)).^2) / (2 * sigma);
    circ_mask = exp(-exp_val);
    
    % Process each frame
    for frame_idx = 1:n_frames
        % Denoise
        frame_denoised = wiener2(frames(:, :, frame_idx), ...
            config.fiber.filter_extent, 1);
        
        % Fiber/vesselness enhancement
        fiber_metric = fibermetric(frame_denoised, ...
            'Thickness', config.fiber.thickness, ...
            'StructureSensitivity', config.fiber.sensitivity);
        
        % Normalize and apply masks
        fiber_norm = fiber_metric / max(fiber_metric(:));
        fiber_enhanced(:, :, frame_idx) = single(frames(:, :, frame_idx)) .* ...
            fiber_norm .* circ_mask;
        
        % Visualization
        if config.fiber.visualize && mod(frame_idx, 50) == 0
            figure(101)
            subplot(1,2,1), imagesc(frames(:, :, frame_idx))
            title(sprintf('Raw Frame %d', frame_idx))
            subplot(1,2,2), imagesc(fiber_enhanced(:, :, frame_idx))
            title('Fiber Enhanced')
            drawnow
        end
    end
end
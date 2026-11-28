function [disp_x, disp_y, registered_frames] = computeDisplacementFields(...
    frames, config)
    %COMPUTEDISPLACEMENTFIELDS Inter-frame image registration via deformable demons
    %
    % USAGE:
    %   [disp_x, disp_y, reg_frames] = computeDisplacementFields(frames, config)
    %
    % DESCRIPTION:
    %   Registers each frame to the previous frame and extracts 2D displacement
    %   field magnitude in X and Y directions.
    %
    % OUTPUTS:
    %   disp_x      - X-direction displacement per frame [n_frames, 1]
    %   disp_y      - Y-direction displacement per frame [n_frames, 1]
    %   reg_frames  - Registered image sequence
    
    n_frames = size(frames, 3);
    disp_x = zeros(n_frames, 1);
    disp_y = zeros(n_frames, 1);
    registered_frames = zeros(size(frames), 'single');
    
    % Initialize
    fixed_frame = frames(:, :, 1);
    registered_frames(:, :, 1) = fixed_frame;
    
    % Process each frame
    for frame_idx = 1:n_frames
        tic;
        moving_frame = frames(:, :, frame_idx);
        
        % Demons registration
        [disp_field, reg_img] = imregdemons(...
            moving_frame, fixed_frame, ...
            config.registration.demons_iterations, ...
            'AccumulatedFieldSmoothing', config.registration.field_smoothing, ...
            'PyramidLevels', config.registration.pyramid_levels, ...
            'DisplayWaitbar', false);
        
        % Extract displacement magnitude
        disp_x(frame_idx) = sum(abs(disp_field(:, :, 1)), 'all');
        disp_y(frame_idx) = sum(abs(disp_field(:, :, 2)), 'all');
        registered_frames(:, :, frame_idx) = reg_img;
        
        % Update reference frame for next iteration
        fixed_frame = frames(:, :, frame_idx);
        
        elapsed_time = toc;
        
        % Visualization
        if config.registration.visualize && mod(frame_idx, 50) == 0
            figure(201)
            subplot(2,2,1), imshowpair(fixed_frame, moving_frame, 'montage')
            title(sprintf('Frame %d (Before)', frame_idx))
            subplot(2,2,2), imshowpair(fixed_frame, reg_img, 'montage')
            title('After Registration')
            subplot(2,2,3), plot(1:frame_idx, disp_x(1:frame_idx), 'b', ...
                'LineWidth', 1.5), hold on
            plot(1:frame_idx, disp_y(1:frame_idx), 'r', 'LineWidth', 1.5)
            xlabel('Frame'), ylabel('Displacement')
            legend('X', 'Y'), grid on
            subplot(2,2,4), bar(elapsed_time, 'k')
            ylabel('Processing time (s)')
            drawnow
        end
        
        % Status update
        if mod(frame_idx, 100) == 0
            fprintf('  Processed %d / %d frames (%.2f s/frame)\n', ...
                frame_idx, n_frames, elapsed_time);
        end
    end
end
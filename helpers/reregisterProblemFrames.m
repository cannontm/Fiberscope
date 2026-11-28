function [registration_data] = reregisterProblemFrames(...
    registration_data, config)
    %REREGISTERPROBLMFRAMES Target re-registration of identified problem frames
    %
    % USAGE:
    %   reg_data = reregisterProblemFrames(reg_data, config)
    %
    % DESCRIPTION:
    %   Re-register specific frames that failed in initial pass
    
    frames_initial = registration_data.frames_initial;
    displacement_fields = registration_data.displacement_fields;
    frames_registered = registration_data.frames_registered;
    
    problem_indices = config.problem_frames.indices;
    n_reregister = config.problem_frames.n_reregister;
    
    fig = figure('Name', 'Problem Frame Re-registration', 'Position', [100, 100, 1000, 800]);
    
    for problem_idx = 1:length(problem_indices)
        reference_frame_num = problem_indices(problem_idx);
        n_frames_to_fix = n_reregister(problem_idx);
        
        fprintf('  Re-registering frames %d-%d (ref: %d)...\n', ...
            reference_frame_num + 1, ...
            reference_frame_num + n_frames_to_fix, ...
            reference_frame_num);
        
        % Prepare reference frame
        ref_frame = single(frames_initial(:, :, reference_frame_num));
        ref_frame = ref_frame .* createCircularMask(size(ref_frame), config);
        ref_frame = clipIntensity(ref_frame, config);
        
        % Re-register subsequent frames
        for frame_offset = 1:n_frames_to_fix
            frame_num = reference_frame_num + frame_offset;
            
            % Prepare moving frame
            mov_frame = single(frames_initial(:, :, frame_num));
            mov_frame = mov_frame .* createCircularMask(size(mov_frame), config);
            mov_frame = clipIntensity(mov_frame, config);
            
            % Register
            tic;
            [displacement_field, registered_img] = imregdemons(...
                mov_frame, ref_frame, ...
                config.registration.demons_iterations_fine, ...
                'AccumulatedFieldSmoothing', config.registration.field_smoothing_fine, ...
                'DisplayWaitbar', false, ...
                'PyramidLevels', config.registration.pyramid_levels);
            elapsed_time = toc;
            
            % Update storage
            displacement_fields(:, :, :, frame_num) = displacement_field;
            frames_registered(:, :, frame_num) = registered_img;
            
            % Visualization
            if mod(frame_offset, 2) == 0
                subplot(2,2,1), imagesc(registered_img)
                title(sprintf('Frame %d (registered)', frame_num))
                
                subplot(2,2,2), imshowpair(registered_img, ref_frame)
                title('Overlay')
                
                disp_magnitude = sqrt(displacement_field(:,:,1).^2 + displacement_field(:,:,2).^2);
                subplot(2,2,3), imagesc(disp_magnitude)
                title('Displacement magnitude')
                colorbar
                
                subplot(2,2,4), text(0.5, 0.5, ...
                    sprintf('Frame: %d\nTime: %.2f s\nDisp: %.0f px', ...
                    frame_num, elapsed_time, sum(disp_magnitude(:))), ...
                    'HorizontalAlignment', 'center', ...
                    'FontSize', 12)
                axis off
                
                drawnow
            end
        end
    end
    
    close(fig)
    
    % Update registration_data
    registration_data.frames_registered = frames_registered;
    registration_data.displacement_fields = displacement_fields;
end

function mask = createCircularMask(frame_size, config)
    %CREATECIRCULARMASK Create Gaussian circular mask
    center = config.intensity.mask_center;
    radius = config.intensity.mask_radius;
    
    [row_grid, col_grid] = ndgrid(1:frame_size(1), 1:frame_size(2));
    sigma = radius^2 / 2;
    mask = exp(-((row_grid - center).^2 + (col_grid - center).^2) / (2 * sigma));
end

function frame_clipped = clipIntensity(frame, config)
    %CLIPINTENSITY Apply intensity clipping and normalization
    frame_clipped = frame;
    frame_clipped(frame_clipped > config.intensity.intensity_max) = ...
        config.intensity.intensity_max;
    frame_clipped(frame_clipped < config.intensity.intensity_min) = ...
        config.intensity.intensity_target_min;
end
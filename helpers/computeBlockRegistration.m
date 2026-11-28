function [mega_displacement_fields] = computeBlockRegistration(...
    registration_data, config)
    %COMPUTEBLOCKREGISTRATION Hierarchical block-to-block registration
    %
    % USAGE:
    %   mega_df = computeBlockRegistration(reg_data, config)
    %
    % DESCRIPTION:
    %   Registers mean images of sequential blocks to correct global drift
    
    frames = registration_data.frames_registered;
    n_frames = size(frames, 3);
    block_size = registration_data.block_size;
    n_blocks = ceil(n_frames / block_size);
    
    % Preallocate displacement fields
    mega_displacement_fields = zeros(size(frames, 1), size(frames, 2), 2, n_blocks, 'single');
    
    % Compute mean image for each block
    block_means = zeros(size(frames, 1), size(frames, 2), n_blocks);
    
    for block_idx = 1:n_blocks
        start_idx = (block_idx - 1) * block_size + 1;
        end_idx = min(block_idx * block_size, n_frames);
        
        % Compute block mean
        block_data = frames(:, :, start_idx:end_idx);
        block_mean = imgaussfilt(mean(block_data, 3, 'omitnan'), ...
            config.block_reference.gaussian_smooth_sigma);
        
        % Normalize intensity
        block_mean = uint8(255 .* normalizeIntensity(double(block_mean), config));
        block_means(:, :, block_idx) = block_mean;
    end
    
    % Register blocks to first block (global reference)
    reference_block = block_means(:, :, 1);
    
    fig = figure('Name', 'Block-Level Registration', 'Position', [100, 100, 1200, 800]);
    
    for block_idx = 2:n_blocks
        fprintf('  Block %d / %d\n', block_idx, n_blocks);
        
        moving_block = block_means(:, :, block_idx);
        
        % Register to reference
        tic;
        [displacement_field, registered_img] = imregdemons(...
            moving_block, reference_block, ...
            config.registration.demons_iterations_block, ...
            'AccumulatedFieldSmoothing', config.registration.field_smoothing_block, ...
            'DisplayWaitbar', false, ...
            'PyramidLevels', config.registration.pyramid_levels);
        elapsed_time = toc;
        
        mega_displacement_fields(:, :, :, block_idx) = displacement_field;
        
        % Visualization
        if config.qc.visualize_progress && mod(block_idx, 5) == 0
            subplot(2,2,1), imagesc(moving_block)
            title(sprintf('Block %d (moving)', block_idx))
            
            subplot(2,2,2), imagesc(registered_img)
            title('After registration')
            
            subplot(2,2,3), imshowpair(reference_block, registered_img)
            title('Overlay with reference')
            
            disp_mag = sqrt(displacement_field(:,:,1).^2 + displacement_field(:,:,2).^2);
            subplot(2,2,4), imagesc(disp_mag, [0, 10])
            colorbar
            title(sprintf('Displacement (%.2f sec)', elapsed_time))
            
            drawnow
        end
    end
    
    close(fig)
end

function normalized = normalizeIntensity(frame, config)
    %NORMALIZEINTENSITY Normalize frame intensity to target range
    intensity_range = config.block_reference.intensity_range;
    min_val = intensity_range(1);
    max_val = intensity_range(2);
    
    normalized = (frame - min_val) / (max_val - min_val);
    normalized = max(0, min(1, normalized));
end
function [frames_final] = performFinalCleanup(frames_input, config)
    %PERFORMFINALCLEANUP Final cleanup registration pass
    %
    % USAGE:
    %   frames_out = performFinalCleanup(frames_in, config)
    %
    % DESCRIPTION:
    %   Register each frame to a rolling reference to remove residual drift
    
    n_frames = size(frames_input, 3);
    cleanup_block_size = config.cleanup.block_size_frames;
    
    frames_final = zeros(size(frames_input), 'like', frames_input);
    
    fig = figure('Name', 'Final Cleanup Registration', 'Position', [100, 100, 1200, 800]);
    
    for frame_idx = 1:n_frames
        % Determine reference block
        block_num = ceil(frame_idx / cleanup_block_size);
        ref_start = (block_num - 1) * cleanup_block_size + 1;
        ref_end = min(block_num * cleanup_block_size, n_frames);
        
        % Use first frame of block as reference
        ref_frame = double(frames_input(:, :, ref_start));
        mov_frame = double(frames_input(:, :, frame_idx));
        
        % Check if alignment already good
        ssim_before = ssim(ref_frame, mov_frame);
        
        if ssim_before < config.cleanup.ssim_threshold
            % Register if needed
            [displacement_field, registered_img] = imregdemons(...
                mov_frame, ref_frame, ...
                config.registration.demons_iterations_cleanup, ...
                'AccumulatedFieldSmoothing', config.registration.field_smoothing_cleanup, ...
                'DisplayWaitbar', false, ...
                'PyramidLevels', config.registration.pyramid_levels);
            
            frames_final(:, :, frame_idx) = uint8(registered_img);
            ssim_after = ssim(ref_frame, registered_img);
        else
            frames_final(:, :, frame_idx) = frames_input(:, :, frame_idx);
            ssim_after = ssim_before;
        end
        
        % Visualization
        if config.qc.visualize_progress && mod(frame_idx, config.cleanup.visualize_interval) == 0
            subplot(2,2,1), imagesc(frames_input(:, :, frame_idx))
            title(sprintf('Frame %d (before cleanup)', frame_idx))
            
            subplot(2,2,2), imagesc(frames_final(:, :, frame_idx))
            title('After cleanup')
            
            subplot(2,2,3), hold on
            scatter(frame_idx, ssim_before, 10, 'r', 'o', 'filled')
            scatter(frame_idx, ssim_after, 10, 'g', 'o', 'filled')
            xlabel('Frame'), ylabel('SSIM')
            legend('Before', 'After')
            ylim([0, 1])
            grid on
            
            subplot(2,2,4), text(0.5, 0.5, ...
                sprintf('Frame: %d\nBlock: %d\nSSIM: %.3f → %.3f', ...
                frame_idx, block_num, ssim_before, ssim_after), ...
                'HorizontalAlignment', 'center', 'FontSize', 12)
            axis off
            
            drawnow
        end
    end
    
    close(fig)
end
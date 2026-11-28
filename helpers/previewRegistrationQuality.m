function [problem_frame_indices] = previewRegistrationQuality(...
    registration_data, config)
    %PREVIEWREGISTRATIONQUALITY Interactively view registration results
    %
    % USAGE:
    %   problem_frames = previewRegistrationQuality(reg_data, config)
    %
    % DESCRIPTION:
    %   Display frames from each registration block to identify failures
    
    frames_reg = registration_data.frames_registered;
    n_frames = size(frames_reg, 3);
    block_size = registration_data.block_size;
    n_blocks = ceil(n_frames / block_size);
    
    problem_frame_indices = [];
    
    fig = figure('Name', 'Registration Quality Preview', 'Position', [100, 100, 1200, 700]);
    
    for block_idx = 1:n_blocks
        % Get frame indices for this block
        start_idx = (block_idx - 1) * block_size + 1;
        end_idx = min(block_idx * block_size, n_frames);
        
        % Show first frame of block vs. reference
        frame_idx = start_idx;
        fixed_idx = max(2, start_idx);
        
        mov_frame = frames_reg(:, :, frame_idx);
        fixed_frame = frames_reg(:, :, fixed_idx);
        
        subplot(1,2,1), imshowpair(mov_frame, fixed_frame, 'montage')
        title(sprintf('Block %d, Frame %d (vs. %d)', block_idx, frame_idx, fixed_idx))
        
        subplot(1,2,2), imshowpair(mov_frame, fixed_frame)
        title('Overlay')
        
        drawnow
        
        % User input
        response = questdlg('Mark this block as problem?', '', 'Yes', 'No', 'No');
        if strcmp(response, 'Yes')
            problem_frame_indices = [problem_frame_indices; frame_idx];
        end
    end
    
    close(fig)
end
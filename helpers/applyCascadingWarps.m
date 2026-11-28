function [frames_registered] = applyCascadingWarps(...
    registration_data, mega_displacement_fields, config)
    %APPLYCASCADINGWARPS Apply hierarchical warps to all frames
    %
    % USAGE:
    %   frames_out = applyCascadingWarps(reg_data, mega_df, config)
    %
    % DESCRIPTION:
    %   For each frame, apply:
    %     1. Per-frame minor displacement field
    %     2. Inter-block major displacement field
    %     3. Cumulative warps from all previous block boundaries
    
    frames_initial = registration_data.frames_initial;
    frames_intermediate = registration_data.frames_registered;
    minor_df = registration_data.displacement_fields;
    
    n_frames = size(frames_initial, 3);
    block_size = registration_data.block_size;
    n_blocks = ceil(n_frames / block_size);
    
    frames_registered = zeros(size(frames_initial), 'like', frames_initial);
    
    % Create block index for each frame
    block_indices = zeros(n_frames, 1);
    for frame_idx = 1:n_frames
        block_indices(frame_idx) = ceil(frame_idx / block_size);
    end
    
    % Process each frame
    for frame_idx = 1:n_frames
        if mod(frame_idx, 100) == 0
            fprintf('  Processing frame %d / %d\n', frame_idx, n_frames);
        end
        
        % Start with original frame
        frame_warped = frames_initial(:, :, frame_idx);
        
        % Apply minor (per-frame) displacement field
        minor_df_frame = minor_df(:, :, :, frame_idx);
        frame_warped = imwarp(frame_warped, minor_df_frame);
        
        % Get current block
        current_block = block_indices(frame_idx);
        
        % Apply major (inter-block) displacement fields
        % Start from current block's major DF
        if current_block > 1
            current_mega_df = mega_displacement_fields(:, :, :, current_block);
            frame_warped = imwarp(frame_warped, current_mega_df);
            
            % Apply cumulative warps from previous block boundaries
            for prev_block = current_block - 1:-1:2
                prev_mega_df = mega_displacement_fields(:, :, :, prev_block);
                frame_warped = imwarp(frame_warped, prev_mega_df);
            end
        end
        
        frames_registered(:, :, frame_idx) = frame_warped;
    end
end
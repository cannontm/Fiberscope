function video_data = loadAndPreprocessFrames(vid_reader, config)
    %LOADANDPREPROCESSFRAMES Load video frames and apply preprocessing
    %
    % USAGE:
    %   video_data = loadAndPreprocessFrames(vid_reader, config)
    %
    % INPUT:
    %   vid_reader  - VideoReader object
    %   config      - Configuration structure
    %
    % OUTPUT:
    %   video_data  - Structure containing:
    %       .frames       - Preprocessed uint8 frame array [H, W, T]
    %       .n_frames     - Total number of frames
    %       .frame_rate   - Frames per second
    
    % Calculate frame indices
    n_frames_total = vid_reader.NumFrames;
    start_time = config.start_time_sec;
    total_duration = config.total_duration_sec;
    start_frame = round((start_time / total_duration) * n_frames_total);
    
    frame_block_size = config.frame_block_size;
    frame_ranges = [
        start_frame + 1, start_frame + frame_block_size;
        start_frame + frame_block_size + 1, start_frame + 2*frame_block_size
    ];
    
    roi_x = config.roi.x_lims;
    roi_y = config.roi.y_lims;
    
    % Preallocate
    n_frames = size(frame_ranges, 1) * frame_block_size;
    roi_width = roi_x(2) - roi_x(1) + 1;
    roi_height = roi_y(2) - roi_y(1) + 1;
    frames = zeros(roi_height, roi_width, n_frames, 'uint8');
    
    % Load and crop frames
    for block = 1:size(frame_ranges, 1)
        frame_range = frame_ranges(block, :);
        raw_frames = read(vid_reader, frame_range);
        
        % Extract ROI and grayscale
        cropped = squeeze(raw_frames(roi_y(1):roi_y(2), ...
                                      roi_x(1):roi_x(2), 1, :));
        
        % Background subtraction
        bg_mask = imgaussfilt(mean(cropped, 3), config.preprocess.bg_gaussian_sigma);
        
        % Photobleaching correction
        time_mean = squeeze(mean(mean(cropped)));
        fit_obj = fit((1:numel(time_mean))', double(time_mean), ...
            config.preprocess.photobleach_model);
        photobleach_curve = feval(fit_obj, 1:numel(time_mean));
        photobleach_curve = photobleach_curve / max(photobleach_curve);
        
        % Apply corrections
        for frame_idx = 1:size(cropped, 3)
            frame_corrected = single(cropped(:, :, frame_idx)) ./ bg_mask;
            frame_corrected = frame_corrected / photobleach_curve(frame_idx);
            frame_corrected(isnan(frame_corrected)) = 0;
            
            % Rescale intensity
            rescale_lims = config.preprocess.rescale_intensity;
            frame_rescaled = (frame_corrected - rescale_lims(1)) / ...
                (rescale_lims(2) - rescale_lims(1));
            frame_rescaled = uint8(255 * clip(frame_rescaled, 0, 1));
            
            global_idx = (block - 1) * frame_block_size + frame_idx;
            frames(:, :, global_idx) = frame_rescaled;
        end
    end
    
    % Assemble output
    video_data.frames = frames;
    video_data.n_frames = n_frames;
    video_data.frame_rate = vid_reader.FrameRate;
    video_data.roi = struct('x', roi_x, 'y', roi_y);
end
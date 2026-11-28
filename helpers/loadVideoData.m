function [video_initial, video_corrected, metadata] = loadVideoData(config)
    %LOADVIDEODATA Load and preprocess video files
    %
    % USAGE:
    %   [vid_init, vid_corr, meta] = loadVideoData(config)
    %
    % OUTPUTS:
    %   video_initial   - Unregistered video [H, W, T]
    %   video_corrected - Motion-corrected video [H, W, T]
    %   metadata        - Video metadata structure
    
    fprintf('  Loading initial video: %s\n', config.video_initial_file);
    if ~isfile(config.video_initial_file)
        error('File not found: %s', config.video_initial_file);
    end
    
    % Load initial video
    vid_reader_init = VideoReader(config.video_initial_file);
    
    % Determine how many frames to load
    if isempty(config.video.max_frames_load)
        n_frames = vid_reader_init.NumFrames;
    else
        n_frames = min(config.video.max_frames_load, vid_reader_init.NumFrames);
    end
    
    % Read frames
    frames_init = read(vid_reader_init, [1, n_frames]);
    video_initial = squeeze(frames_init(:, :, config.video.color_channel, :));
    
    fprintf('  Loading corrected video: %s\n', config.video_corrected_file);
    if ~isfile(config.video_corrected_file)
        error('File not found: %s', config.video_corrected_file);
    end
    
    % Load corrected video
    vid_reader_corr = VideoReader(config.video_corrected_file);
    frames_corr = read(vid_reader_corr, [1, n_frames]);
    video_corrected = squeeze(frames_corr(:, :, config.video.color_channel, :));
    
    % Verify dimensions match
    if ~isequal(size(video_initial), size(video_corrected))
        error('Video dimensions do not match!');
    end
    
    % Crop ROI if specified
    if ~isempty(config.video.crop_roi)
        roi = config.video.crop_roi;
        video_initial = video_initial(roi(2):roi(4), roi(1):roi(3), :);
        video_corrected = video_corrected(roi(2):roi(4), roi(1):roi(3), :);
    end
    
    % Assemble metadata
    metadata.n_frames = size(video_initial, 3);
    metadata.height = size(video_initial, 1);
    metadata.width = size(video_initial, 2);
    metadata.frame_rate = config.video.frame_rate;
    metadata.duration_sec = metadata.n_frames / metadata.frame_rate;
    
    fprintf('  Video loaded: %d frames, %.1f seconds\n', ...
        metadata.n_frames, metadata.duration_sec);
end
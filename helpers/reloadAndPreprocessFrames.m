function video_data = reloadAndPreprocessFrames(vid_reader, config)
    %RELOADANDPREPROCESSFRAMES Reload frames with GCaMP-specific preprocessing
    %
    % Similar to loadAndPreprocessFrames but uses wider contrast range
    % for fluorescence data
    
    video_data = loadAndPreprocessFrames(vid_reader, config);
    
    % Override with GCaMP rescaling
    frames = video_data.frames;
    rescale_lims = config.gcamp.rescale_intensity;
    
    for frame_idx = 1:size(frames, 3)
        frame_norm = imgaussfilt(single(frames(:, :, frame_idx)) / 255, [1.5, 1.5]);
        frame_rescaled = (frame_norm - rescale_lims(1)) / ...
            (rescale_lims(2) - rescale_lims(1));
        frames(:, :, frame_idx) = uint8(255 * clip(frame_rescaled, 0, 1));
    end
    
    video_data.frames = frames;
end
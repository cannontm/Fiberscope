function [roi_x, roi_y] = selectROI(vid_reader, config)
    %SELECTROI Interactive ROI selection from video frames
    %
    % USAGE:
    %   [roi_x, roi_y] = selectROI(vid_reader, config)
    %
    % INPUTS:
    %   vid_reader  - VideoReader object
    %   config      - Configuration structure with test_frame_range
    %
    % OUTPUTS:
    %   roi_x       - [x_min, x_max] column indices
    %   roi_y       - [y_min, y_max] row indices
    
    % Load test frames to visualize
    test_range = config.roi.test_frame_range;
    test_frames = read(vid_reader, test_range);
    test_img = mean(squeeze(test_frames(:, :, 1, :)), 3);
    
    % Display and wait for user ROI input
    fig = figure('Name', 'Select ROI - Adjust axis limits then press Enter');
    imagesc(test_img)
    colormap gray
    
    % Initial axis limits from config (user can adjust)
    axis([config.roi.x_lims, config.roi.y_lims])
    xlabel('X (pixels)')
    ylabel('Y (pixels)')
    title('Select ROI region. Adjust axis limits then press Enter.')
    
    % Wait for user to adjust and confirm
    input('Press ENTER after adjusting ROI boundaries...', 's');
    
    % Extract final axis limits
    ax_limits = axis();
    roi_x = [ax_limits(1), ax_limits(2)];
    roi_y = [ax_limits(3), ax_limits(4)];
    
    close(fig)
end
function [projections] = computeProjections(video_initial, video_corrected, config)
    %COMPUTEPROJECTIONS Compute spatial summary projections
    %
    % USAGE:
    %   proj = computeProjections(vid_init, vid_corr, config)
    %
    % OUTPUTS:
    %   projections - Structure with:
    %       .mean_initial/corrected   - Mean intensity along time
    %       .max_initial/corrected    - Maximum intensity along time
    %       .std_initial/corrected    - Std dev along time
    
    if config.projections.compute_mean
        projections.mean_initial = mean(video_initial, 3);
        projections.mean_corrected = mean(video_corrected, 3);
    end
    
    if config.projections.compute_max
        projections.max_initial = max(video_initial, [], 3);
        projections.max_corrected = max(video_corrected, [], 3);
    end
    
    if config.projections.compute_std
        projections.std_initial = std(double(video_initial), [], 3);
        projections.std_corrected = std(double(video_corrected), [], 3);
    end
    
    % Compute sharpness of projections
    projections.mean_sharpness_initial = computeSharpness(projections.mean_initial);
    projections.mean_sharpness_corrected = computeSharpness(projections.mean_corrected);
    
    projections.max_sharpness_initial = computeSharpness(projections.max_initial);
    projections.max_sharpness_corrected = computeSharpness(projections.max_corrected);
end

function sharpness = computeSharpness(image)
    %COMPUTESHARPNESS Compute image sharpness using Laplacian
    kernel = [0, -1, 0; -1, 4, -1; 0, -1, 0];
    laplacian = conv2(double(image), kernel, 'same');
    sharpness = std(laplacian(:));
end
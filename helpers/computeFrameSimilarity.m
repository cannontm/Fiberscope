function [similarity_metrics] = computeFrameSimilarity(...
    video_initial, video_corrected, config)
    %COMPUTEFRAMESIMILARITY Compare each frame to mean using SSIM
    %
    % USAGE:
    %   sim_metrics = computeFrameSimilarity(vid_init, vid_corr, config)
    %
    % OUTPUTS:
    %   similarity_metrics - Structure with:
    %       .ssim_initial/corrected      - Per-frame SSIM values
    %       .mean_reference_initial/corr - Reference mean images
    
    n_frames = size(video_initial, 3);
    
    % Compute mean reference images
    mean_ref_init = uint8(mean(video_initial, 3));
    mean_ref_corr = uint8(mean(video_corrected, 3));
    
    % Preallocate
    ssim_initial = zeros(n_frames, 1);
    ssim_corrected = zeros(n_frames, 1);
    
    % Compute SSIM for each frame
    fprintf('  Computing SSIM for %d frames...\n', n_frames);
    
    for frame_idx = 1:n_frames
        if mod(frame_idx, 100) == 0
            fprintf('    Frame %d / %d\n', frame_idx, n_frames);
        end
        
        ssim_initial(frame_idx) = ssim(video_initial(:, :, frame_idx), mean_ref_init);
        ssim_corrected(frame_idx) = ssim(video_corrected(:, :, frame_idx), mean_ref_corr);
    end
    
    % Assemble output
    similarity_metrics.ssim_initial = ssim_initial;
    similarity_metrics.ssim_corrected = ssim_corrected;
    similarity_metrics.mean_reference_initial = mean_ref_init;
    similarity_metrics.mean_reference_corrected = mean_ref_corr;
    
    % Compute improvement statistics
    similarity_metrics.ssim_improvement = ssim_corrected - ssim_initial;
    similarity_metrics.mean_improvement = mean(similarity_metrics.ssim_improvement);
    similarity_metrics.std_improvement = std(similarity_metrics.ssim_improvement);
end
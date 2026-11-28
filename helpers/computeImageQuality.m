function [quality_metrics] = computeImageQuality(...
    video_initial, video_corrected, config)
    %COMPUTEIMAGEQUALITY Compute various image quality metrics per frame
    %
    % USAGE:
    %   qual = computeImageQuality(vid_init, vid_corr, config)
    
    n_frames = size(video_initial, 3);
    
    sharpness_initial = zeros(n_frames, 1);
    sharpness_corrected = zeros(n_frames, 1);
    entropy_initial = zeros(n_frames, 1);
    entropy_corrected = zeros(n_frames, 1);
    contrast_initial = zeros(n_frames, 1);
    contrast_corrected = zeros(n_frames, 1);
    
    fprintf('  Computing image quality metrics for %d frames...\n', n_frames);
    
    for frame_idx = 1:n_frames
        if mod(frame_idx, 100) == 0
            fprintf('    Frame %d / %d\n', frame_idx, n_frames);
        end
        
        % Sharpness (Laplacian)
        if config.metrics.compute_sharpness
            sharpness_initial(frame_idx) = computeSharpness(video_initial(:, :, frame_idx));
            sharpness_corrected(frame_idx) = computeSharpness(video_corrected(:, :, frame_idx));
        end
        
        % Entropy (information content)
        if config.metrics.compute_entropy
            entropy_initial(frame_idx) = computeEntropy(video_initial(:, :, frame_idx));
            entropy_corrected(frame_idx) = computeEntropy(video_corrected(:, :, frame_idx));
        end
        
        % Contrast (std dev of pixel values)
        if config.metrics.compute_sharpness
            contrast_initial(frame_idx) = std(double(video_initial(:, :, frame_idx)), [], 'all');
            contrast_corrected(frame_idx) = std(double(video_corrected(:, :, frame_idx)), [], 'all');
        end
    end
    
    % Assemble output
    quality_metrics.sharpness_initial = sharpness_initial;
    quality_metrics.sharpness_corrected = sharpness_corrected;
    quality_metrics.entropy_initial = entropy_initial;
    quality_metrics.entropy_corrected = entropy_corrected;
    quality_metrics.contrast_initial = contrast_initial;
    quality_metrics.contrast_corrected = contrast_corrected;
end

function sharpness = computeSharpness(image)
    %COMPUTESHARPNESS Compute sharpness using Laplacian variance
    kernel = [0, -1, 0; -1, 4, -1; 0, -1, 0];
    laplacian = conv2(double(image), kernel, 'same');
    sharpness = var(laplacian(:));
end

function entropy = computeEntropy(image)
    %COMPUTEENTROPY Compute Shannon entropy
    img_norm = double(image) / 255;  % Normalize to [0,1]
    img_norm = img_norm(img_norm > 0);  % Remove zeros
    
    p = hist(img_norm(:), 256) / numel(img_norm);
    p = p(p > 0);
    entropy = -sum(p .* log2(p));
end
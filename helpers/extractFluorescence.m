function [fluor_metrics] = extractFluorescence(gcamp_frames, config)
    %EXTRACTFLUORESCENCE Extract spatiotemporal fluorescence metrics
    %
    % USAGE:
    %   fluor_metrics = extractFluorescence(gcamp_frames, config)
    %
    % INPUTS:
    %   gcamp_frames  - Preprocessed GCaMP video [height, width, frames]
    %   config        - Configuration structure
    %
    % OUTPUTS:
    %   fluor_metrics - Structure containing:
    %       .f_mean     - Mean fluorescence per frame
    %       .f_std      - Std dev of fluorescence per frame
    %       .deltaf_f   - Normalized ΔF/F per frame
    %       .baseline   - Baseline fluorescence level
    %       .snr        - Signal-to-noise ratio
    
    n_frames = size(gcamp_frames, 3);
    n_pixels = size(gcamp_frames, 1) * size(gcamp_frames, 2);
    
    % Convert to single for processing
    frames_double = double(gcamp_frames);
    
    % Spatial averaging (mean fluorescence across FOV)
    f_mean = squeeze(mean(mean(frames_double, 1), 2));
    
    % Spatial std (noise estimate)
    f_std = zeros(n_frames, 1);
    for frame_idx = 1:n_frames
        f_std(frame_idx) = std(reshape(frames_double(:, :, frame_idx), 1, n_pixels));
    end
    
    % Baseline fluorescence (20th percentile, robust to activity)
    baseline = prctile(f_mean, config.fluor.baseline_percentile);
    
    % ΔF/F normalization
    deltaf_f = (f_mean - baseline) / baseline;
    
    % Signal-to-noise ratio
    snr = mean(f_mean) / mean(f_std);
    
    % Compile output
    fluor_metrics.f_mean = f_mean;
    fluor_metrics.f_std = f_std;
    fluor_metrics.deltaf_f = deltaf_f;
    fluor_metrics.baseline = baseline;
    fluor_metrics.snr = snr;
    fluor_metrics.n_frames = n_frames;
end
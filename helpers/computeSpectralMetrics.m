function [spectral_metrics] = computeSpectralMetrics(...
    deltaf_f, disp_x, disp_y, frame_rate, config)
    %COMPUTESPECTRALMETRICS Compute frequency-domain properties
    %
    % USAGE:
    %   spectral_metrics = computeSpectralMetrics(...)
    
    % Total motion
    total_motion = sqrt(disp_x.^2 + disp_y.^2);
    
    % FFT of fluorescence
    [pxx_fluor, freq] = pwelch(deltaf_f - mean(deltaf_f), [], [], ...
        config.spectral.nfft, frame_rate);
    
    % FFT of motion
    [pxx_motion, ~] = pwelch(total_motion - mean(total_motion), [], [], ...
        config.spectral.nfft, frame_rate);
    
    % Dominant frequencies
    [~, idx_fluor] = max(pxx_fluor);
    [~, idx_motion] = max(pxx_motion);
    
    spectral_metrics.frequency = freq;
    spectral_metrics.pxx_fluor = pxx_fluor;
    spectral_metrics.pxx_motion = pxx_motion;
    spectral_metrics.fluor_dominant_freq = freq(idx_fluor);
    spectral_metrics.motion_dominant_freq = freq(idx_motion);
    
    % Power in frequency bands
    band_low_idx = find(freq >= config.spectral.freq_band_low, 1);
    band_high_idx = find(freq <= config.spectral.freq_band_high, 1, 'last');
    
    spectral_metrics.power_slow_band = sum(pxx_motion(band_low_idx:band_high_idx));
    spectral_metrics.power_total = sum(pxx_motion);
end
function fig = visualizeSpectralAnalysis(spectral_metrics)
    %VISUALIZESPECTRALANALYSIS Power spectral density plots
    
    fig = figure('Name', 'Spectral Analysis', 'Position', [100, 100, 1200, 600]);
    
    freq = spectral_metrics.frequency;
    
    % Fluorescence spectrum
    subplot(1,2,1)
    semilogy(freq, spectral_metrics.pxx_fluor, 'b', 'LineWidth', 1.5)
    xlabel('Frequency (Hz)')
    ylabel('Power (a.u.)')
    title('GCaMP Fluorescence Spectrum')
    grid on
    xlim([0, 2])
    
    % Motion spectrum
    subplot(1,2,2)
    semilogy(freq, spectral_metrics.pxx_motion, 'r', 'LineWidth', 1.5)
    xlabel('Frequency (Hz)')
    ylabel('Power (a.u.)')
    title('Motion Spectrum')
    grid on
    xlim([0, 2])
end
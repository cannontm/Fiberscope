function generateSummaryReport(metrics, output_prefix)
    %GENERATESUMMARYREPORT Create human-readable analysis report
    
    report_file = sprintf('%s_report.txt', output_prefix);
    fid = fopen(report_file, 'w');
    
    fprintf(fid, '═══════════════════════════════════════════════════════════\n');
    fprintf(fid, '     COLON MOTILITY & NEURAL ACTIVITY ANALYSIS REPORT\n');
    fprintf(fid, '═══════════════════════════════════════════════════════════\n\n');
    
    fprintf(fid, 'ANALYSIS DATE: %s\n\n', metrics.timestamp);
    
    % Fluorescence Section
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  FLUORESCENCE METRICS (GCaMP)\n');
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  Mean intensity:           %.1f ± %.1f a.u.\n', ...
        mean(metrics.fluor.f_mean), std(metrics.fluor.f_mean));
    fprintf(fid, '  Baseline fluorescence:    %.1f a.u.\n', metrics.fluor.baseline);
    fprintf(fid, '  Mean ΔF/F:                %.4f ± %.4f\n', ...
        mean(metrics.fluor.deltaf_f), std(metrics.fluor.deltaf_f));
    fprintf(fid, '  Signal-to-noise ratio:    %.2f\n\n', metrics.fluor.snr);
    
    % Events Section
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  CALCIUM TRANSIENT EVENTS\n');
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  Total events detected:    %d\n', metrics.events.n_events);
    fprintf(fid, '  Mean event duration:      %.1f ± %.1f frames\n', ...
        mean(metrics.events.duration_frames), std(metrics.events.duration_frames));
    fprintf(fid, '  Mean event amplitude:     %.3f ± %.3f ΔF/F\n', ...
        mean(metrics.events.amplitude), std(metrics.events.amplitude));
    fprintf(fid, '  Event rate:               %.2f events/min\n\n', ...
        metrics.events.n_events * 60 / metrics.fluor.n_frames * 30);  % Assuming 30 Hz
    
    % Motion Section
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  MOTION DYNAMICS\n');
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  Total displacement:       %.0f pixels\n', ...
        metrics.motion.total_displacement);
    fprintf(fid, '  Mean velocity:            %.2f ± %.2f pixels/sec\n', ...
        metrics.motion.mean_velocity, std(metrics.motion.velocity));
    fprintf(fid, '  Maximum velocity:         %.2f pixels/sec\n', ...
        metrics.motion.max_velocity);
    fprintf(fid, '  Mean acceleration:        %.2f pixels/sec²\n', ...
        metrics.motion.mean_acceleration);
    fprintf(fid, '  Motion entropy:           %.3f (0=periodic, 1=random)\n', ...
        metrics.motion.entropy);
    fprintf(fid, '  Fraction time moving:     %.1f%%\n', ...
        100 * metrics.motion.fraction_moving);
    fprintf(fid, '  Number of motion bouts:   %d\n\n', ...
        metrics.motion.n_motion_bouts);
    
    % Spectral Section
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  SPECTRAL PROPERTIES\n');
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  Dominant freq (fluor):    %.3f Hz\n', ...
        metrics.spectral.fluor_dominant_freq);
    fprintf(fid, '  Dominant freq (motion):   %.3f Hz\n', ...
        metrics.spectral.motion_dominant_freq);
    fprintf(fid, '  Power in slow band:       %.3f (0.1-2 Hz)\n', ...
        metrics.spectral.power_slow_band);
    fprintf(fid, '  Relative slow/total:      %.3f%%\n\n', ...
        100 * metrics.spectral.power_slow_band / metrics.spectral.power_total);
    
    % Correlation Section
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  MOTION-ACTIVITY CORRELATION\n');
    fprintf(fid, '───────────────────────────────────────────────────────────\n');
    fprintf(fid, '  Pearson r (fluor vs motion):     %.4f (p = %.2e)\n', ...
        metrics.correlation.r_fluor_motion, metrics.correlation.p_fluor_motion);
    fprintf(fid, '  Max cross-correlation:           %.4f\n', ...
        metrics.correlation.max_corr);
    fprintf(fid, '  Time lag at max corr:            %.3f seconds\n', ...
        metrics.correlation.max_corr_lag_sec);
    fprintf(fid, '  Events preceded by motion:       %.1f%%\n\n', ...
        100 * metrics.correlation.events_with_preceding_motion);
    
    fprintf(fid, '═══════════════════════════════════════════════════════════\n');
    fclose(fid);
    
    fprintf('Report saved to: %s\n', report_file);
end
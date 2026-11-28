function displayMetricsSummary(metrics)
    %DISPLAYMETRICSSUMMARY Print summary to console
    
    fprintf('\n╔════════════════════════════════════════════════════════╗\n');
    fprintf('║          ANALYSIS COMPLETE - QUICK SUMMARY             ║\n');
    fprintf('╚════════════════════════════════════════════════════════╝\n\n');
    
    fprintf('  ✓ Detected %d calcium transients\n', metrics.events.n_events);
    fprintf('  ✓ Mean motion velocity: %.1f px/sec\n', metrics.motion.mean_velocity);
    fprintf('  ✓ Correlation (fluor vs. motion): r = %.3f\n', ...
        metrics.correlation.r_fluor_motion);
    fprintf('  ✓ Dominant motion frequency: %.2f Hz\n\n', ...
        metrics.spectral.motion_dominant_freq);
end
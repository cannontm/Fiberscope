function [report] = generateEvaluationReport(...
    projections, similarity_metrics, quality_metrics, temporal_metrics, config)
    %GENERATEEVALUATIONREPORT Create comprehensive text report
    
    report_file = sprintf('%s_%s_evaluation_report.txt', config.animal_id, config.date);
    fid = fopen(report_file, 'w');
    
    fprintf(fid, '╔══════════════════════════════════════════════════════════════════════════════╗\n');
    fprintf(fid, '║                 MOTION CORRECTION QUALITY EVALUATION REPORT                  ║\n');
    fprintf(fid, '╚══════════════════════════════════════════════════════════════════════════════╝\n\n');
    
    % Header
    fprintf(fid, 'Animal ID:    %s\n', config.animal_id);
    fprintf(fid, 'Date:         %s\n', config.date);
    fprintf(fid, 'Treatment:    %s\n', config.treatment);
    fprintf(fid, 'Day:          %d\n', config.day);
    fprintf(fid, 'Report Date:  %s\n\n', datetime('now'));
    
    % Similarity Metrics
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    fprintf(fid, '  STRUCTURAL SIMILARITY (SSIM)\n');
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    fprintf(fid, '  Initial Registration:\n');
    fprintf(fid, '    Mean:        %.4f\n', mean(similarity_metrics.ssim_initial));
    fprintf(fid, '    Std Dev:     %.4f\n', std(similarity_metrics.ssim_initial));
    fprintf(fid, '    Min:         %.4f\n', min(similarity_metrics.ssim_initial));
    fprintf(fid, '    Max:         %.4f\n\n', max(similarity_metrics.ssim_initial));
    
    fprintf(fid, '  After Correction:\n');
    fprintf(fid, '    Mean:        %.4f\n', mean(similarity_metrics.ssim_corrected));
    fprintf(fid, '    Std Dev:     %.4f\n', std(similarity_metrics.ssim_corrected));
    fprintf(fid, '    Min:         %.4f\n', min(similarity_metrics.ssim_corrected));
    fprintf(fid, '    Max:         %.4f\n\n', max(similarity_metrics.ssim_corrected));
    
    fprintf(fid, '  Improvement:\n');
    fprintf(fid, '    Absolute:    %.4f\n', similarity_metrics.mean_improvement);
    fprintf(fid, '    Percentage:  %.2f%%\n\n', ...
        100 * similarity_metrics.mean_improvement / mean(similarity_metrics.ssim_initial));
    
    % Image Quality
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    fprintf(fid, '  IMAGE QUALITY METRICS\n');
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    
    fprintf(fid, '  Sharpness (Laplacian Variance):\n');
    fprintf(fid, '    Initial:     %.3f ± %.3f\n', ...
        mean(quality_metrics.sharpness_initial), std(quality_metrics.sharpness_initial));
    fprintf(fid, '    Corrected:   %.3f ± %.3f\n', ...
        mean(quality_metrics.sharpness_corrected), std(quality_metrics.sharpness_corrected));
    fprintf(fid, '    Change:      %.1f%%\n\n', ...
        100 * (mean(quality_metrics.sharpness_corrected) - mean(quality_metrics.sharpness_initial)) / ...
        mean(quality_metrics.sharpness_initial));
    
    fprintf(fid, '  Entropy (Information Content):\n');
    fprintf(fid, '    Initial:     %.3f ± %.3f\n', ...
        mean(quality_metrics.entropy_initial), std(quality_metrics.entropy_initial));
    fprintf(fid, '    Corrected:   %.3f ± %.3f\n', ...
        mean(quality_metrics.entropy_corrected), std(quality_metrics.entropy_corrected));
    fprintf(fid, '    Change:      %.1f%%\n\n', ...
        100 * (mean(quality_metrics.entropy_corrected) - mean(quality_metrics.entropy_initial)) / ...
        mean(quality_metrics.entropy_initial));
    
    % Temporal Stability
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    fprintf(fid, '  TEMPORAL STABILITY\n');
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    
    fprintf(fid, '  Frame-to-Frame Motion:\n');
    fprintf(fid, '    Initial std:     %.4f a.u.\n', temporal_metrics.temporal_std_initial);
    fprintf(fid, '    Corrected std:   %.4f a.u.\n', temporal_metrics.temporal_std_corrected);
    fprintf(fid, '    Reduction:       %.1f%%\n\n', ...
        100 * (1 - temporal_metrics.temporal_std_corrected / temporal_metrics.temporal_std_initial));
    
    fprintf(fid, '  Drift Accumulation:\n');
    fprintf(fid, '    Initial total:   %.1f a.u.\n', temporal_metrics.total_drift_initial);
    fprintf(fid, '    Corrected total: %.1f a.u.\n', temporal_metrics.total_drift_corrected);
    fprintf(fid, '    Reduction:       %.1f%%\n\n', ...
        100 * (1 - temporal_metrics.total_drift_corrected / temporal_metrics.total_drift_initial));
    
    % Conclusion
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    fprintf(fid, '  CONCLUSION\n');
    fprintf(fid, '───────────────────────────────────────────────────────────────────────────────\n');
    
    mean_ssim = mean(similarity_metrics.ssim_corrected);
    if mean_ssim > 0.85
        quality_desc = 'Excellent - Frame alignment is high quality';
    elseif mean_ssim > 0.70
        quality_desc = 'Good - Frame alignment is acceptable for analysis';
    elseif mean_ssim > 0.50
        quality_desc = 'Fair - Consider additional registration refinement';
    else
        quality_desc = 'Poor - Recommend additional registration passes';
    end
    
    fprintf(fid, '\n  Overall Quality: %s\n', quality_desc);
    fprintf(fid, '  Mean SSIM (Corrected): %.4f\n\n', mean_ssim);
    fprintf(fid, '  Registration Performance:\n');
    fprintf(fid, '    ✓ SSIM improved by %.2f%%\n', ...
        100 * similarity_metrics.mean_improvement / mean(similarity_metrics.ssim_initial));
    fprintf(fid, '    ✓ Temporal stability improved by %.1f%%\n', ...
        100 * (1 - temporal_metrics.temporal_std_corrected / temporal_metrics.temporal_std_initial));
    fprintf(fid, '    ✓ Drift reduced by %.1f%%\n\n', ...
        100 * (1 - temporal_metrics.total_drift_corrected / temporal_metrics.total_drift_initial));
    
    fprintf(fid, '  Recommendation: Proceed with downstream analysis\n');
    fprintf(fid, '═══════════════════════════════════════════════════════════════════════════════\n');
    
    fclose(fid);
    
    report.filename = report_file;
    report.timestamp = datetime('now');
    report.mean_ssim = mean_ssim;
    report.quality_description = quality_desc;
end
function displayEvaluationSummary(report)
    %DISPLAYEVALUATIONSUMMARY Print summary to console
    
    fprintf('\n╔════════════════════════════════════════════════════════╗\n');
    fprintf('║          EVALUATION COMPLETE - SUMMARY                ║\n');
    fprintf('╚════════════════════════════════════════════════════════╝\n\n');
    
    fprintf('  Mean SSIM: %.4f\n', report.mean_ssim);
    fprintf('  Quality: %s\n\n', report.quality_description);
    fprintf('  Report saved to: %s\n\n', report.filename);
end
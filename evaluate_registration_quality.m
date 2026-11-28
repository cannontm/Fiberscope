%% MOTION CORRECTION QUALITY EVALUATION
%
% This script quantitatively and qualitatively evaluates the performance of
% motion correction by comparing before/after registration across multiple
% metrics.
%
% WORKFLOW:
%   1. Load original and motion-corrected video stacks
%   2. Compute spatial summary projections (mean, max, std)
%   3. Calculate temporal stability metrics for each frame
%   4. Compute image quality metrics (SSIM, sharpness, entropy)
%   5. Analyze frame-to-frame consistency
%   6. Generate comprehensive quality report
%   7. Create publication-quality visualizations
%
% REQUIREMENTS:
%   - Image Processing Toolbox
%   - Registered video files from refine_motion_correction.m
%   - Helper functions in ./helpers/
%
% AUTHOR: [Your Name]
% DATE: [Date]
% VERSION: 1.0

clear; close all; clc;

%% ============ CONFIGURATION ============

% === Input Files ===
CONFIG.video_initial_file = "C6_0413_Initial.mp4";      % Unregistered
CONFIG.video_corrected_file = "C6_0413_Corrected.mp4";  % Motion-corrected

% === Animal/Experiment Metadata ===
CONFIG.animal_id = "Cage6";
CONFIG.date = "0413";
CONFIG.treatment = "DSS";
CONFIG.day = 16;

% === Video Processing ===
CONFIG.video.frame_rate = 30;              % Frames per second
CONFIG.video.color_channel = 1;            % Which color channel (usually 1 for grayscale)
CONFIG.video.crop_roi = [];                % Leave empty for full FOV, or [x1, y1, x2, y2]
CONFIG.video.max_frames_load = [];         % Leave empty to load all, or specify max

% === Image Quality Metrics ===
CONFIG.metrics.compute_ssim = 1;           % Structural similarity
CONFIG.metrics.compute_sharpness = 1;      % Laplacian sharpness
CONFIG.metrics.compute_entropy = 1;        % Information content
CONFIG.metrics.compute_temporal_std = 1;   % Frame-to-frame variability
CONFIG.metrics.compute_power_spectrum = 1; % Frequency content

% === Projection Settings ===
CONFIG.projections.compute_mean = 1;
CONFIG.projections.compute_max = 1;
CONFIG.projections.compute_std = 1;

% === Visualization ===
CONFIG.visualization.show_intermediate = 1;
CONFIG.visualization.save_figures = 1;
CONFIG.visualization.figure_dpi = 150;
CONFIG.visualization.colormap = 'gray';

% === Quality Thresholds (for interpretation) ===
CONFIG.thresholds.ssim_excellent = 0.85;   % Excellent alignment
CONFIG.thresholds.ssim_good = 0.70;        % Good alignment
CONFIG.thresholds.ssim_poor = 0.50;        % Poor alignment

%% ============ STEP 1: LOAD VIDEO DATA ============

fprintf('[1/6] Loading video data...\n');

[video_initial, video_corrected, metadata] = loadVideoData(CONFIG);

fprintf('  Initial video:   [%d, %d, %d frames]\n', ...
    size(video_initial, 1), size(video_initial, 2), size(video_initial, 3));
fprintf('  Corrected video: [%d, %d, %d frames]\n', ...
    size(video_corrected, 1), size(video_corrected, 2), size(video_corrected, 3));

%% ============ STEP 2: COMPUTE SPATIAL PROJECTIONS ============

fprintf('[2/6] Computing spatial projections...\n');

[projections] = computeProjections(video_initial, video_corrected, CONFIG);

fprintf('  Mean intensity (initial):   %.1f a.u.\n', mean(projections.mean_initial(:)));
fprintf('  Mean intensity (corrected): %.1f a.u.\n', mean(projections.mean_corrected(:)));
fprintf('  Dynamic range (initial):    %.1f a.u.\n', ...
    max(projections.max_initial(:)) - min(projections.max_initial(:)));
fprintf('  Dynamic range (corrected):  %.1f a.u.\n', ...
    max(projections.max_corrected(:)) - min(projections.max_corrected(:)));

%% ============ STEP 3: COMPUTE FRAME-TO-MEAN SIMILARITY ============

fprintf('[3/6] Computing frame-to-mean similarity metrics...\n');

[similarity_metrics] = computeFrameSimilarity(...
    video_initial, video_corrected, CONFIG);

fprintf('  Mean SSIM (initial):   %.4f ± %.4f\n', ...
    mean(similarity_metrics.ssim_initial), std(similarity_metrics.ssim_initial));
fprintf('  Mean SSIM (corrected): %.4f ± %.4f\n', ...
    mean(similarity_metrics.ssim_corrected), std(similarity_metrics.ssim_corrected));
fprintf('  SSIM improvement:      %.4f (%.1f%%)\n', ...
    mean(similarity_metrics.ssim_corrected) - mean(similarity_metrics.ssim_initial), ...
    100 * (mean(similarity_metrics.ssim_corrected) - mean(similarity_metrics.ssim_initial)) / ...
    mean(similarity_metrics.ssim_initial));

%% ============ STEP 4: COMPUTE IMAGE QUALITY METRICS ============

fprintf('[4/6] Computing image quality metrics...\n');

[quality_metrics] = computeImageQuality(...
    video_initial, video_corrected, CONFIG);

fprintf('  Sharpness (initial):   %.3f ± %.3f\n', ...
    mean(quality_metrics.sharpness_initial), std(quality_metrics.sharpness_initial));
fprintf('  Sharpness (corrected): %.3f ± %.3f\n', ...
    mean(quality_metrics.sharpness_corrected), std(quality_metrics.sharpness_corrected));
fprintf('  Entropy (initial):     %.3f ± %.3f\n', ...
    mean(quality_metrics.entropy_initial), std(quality_metrics.entropy_initial));
fprintf('  Entropy (corrected):   %.3f ± %.3f\n', ...
    mean(quality_metrics.entropy_corrected), std(quality_metrics.entropy_corrected));

%% ============ STEP 5: COMPUTE TEMPORAL STABILITY ============

fprintf('[5/6] Computing temporal stability metrics...\n');

[temporal_metrics] = computeTemporalStability(...
    video_initial, video_corrected, quality_metrics, CONFIG);

fprintf('  Temporal std (initial):   %.3f\n', temporal_metrics.temporal_std_initial);
fprintf('  Temporal std (corrected): %.3f\n', temporal_metrics.temporal_std_corrected);
fprintf('  Stability improvement:    %.1f%%\n', ...
    100 * (1 - temporal_metrics.temporal_std_corrected / temporal_metrics.temporal_std_initial));

%% ============ STEP 6: GENERATE VISUALIZATIONS ============

fprintf('[6/6] Generating visualizations...\n');

fig1 = visualizeProjections(projections, CONFIG);
fig2 = visualizeFrameSimilarity(similarity_metrics, CONFIG);
fig3 = visualizeImageQuality(quality_metrics, CONFIG);
fig4 = visualizeTemporalStability(temporal_metrics, CONFIG);
fig5 = visualizeSummaryComparison(...
    projections, similarity_metrics, quality_metrics, temporal_metrics, CONFIG);

%% ============ GENERATE SUMMARY REPORT ============

fprintf('\nGenerating comprehensive evaluation report...\n');

[report] = generateEvaluationReport(...
    projections, similarity_metrics, quality_metrics, temporal_metrics, CONFIG);

%% ============ SAVE RESULTS ============

fprintf('\nSaving evaluation results...\n');

EVALUATION.projections = projections;
EVALUATION.similarity = similarity_metrics;
EVALUATION.quality = quality_metrics;
EVALUATION.temporal = temporal_metrics;
EVALUATION.report = report;
EVALUATION.config = CONFIG;
EVALUATION.timestamp = datetime('now');

output_filename = sprintf('%s_%s_evaluation.mat', CONFIG.animal_id, CONFIG.date);
save(output_filename, 'EVALUATION', '-v7.3');
fprintf('  Saved: %s\n', output_filename);

% Save figures
if CONFIG.visualization.save_figures
    fprintf('Saving figures...\n');
    saveFigures({fig1, fig2, fig3, fig4, fig5}, CONFIG);
end

fprintf('\n✓ Evaluation complete!\n');
displayEvaluationSummary(report);
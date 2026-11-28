%% COLON MOTILITY ANALYSIS - POST-PROCESSING PIPELINE
%
% This script performs post-hoc analysis on displacement fields and GCaMP
% fluorescence data extracted from fiber-optic imaging of mouse colon.
%
% WORKFLOW:
%   1. Load previously processed video data and displacement fields
%   2. Extract fluorescence time series with ΔF/F normalization
%   3. Detect calcium transients and events
%   4. Correlate motion dynamics with neural activity
%   5. Compute spectral properties (frequency content)
%   6. Generate summary statistics and comprehensive visualizations
%
% REQUIREMENTS:
%   - Signal Processing Toolbox (spectral analysis)
%   - Previously run: analyze_colon_motility.m
%   - Helper functions in ./helpers/
%
% INPUT:
%   - Saved .mat file from analyze_colon_motility.m
%
% OUTPUTS:
%   - Metrics structure with all extracted features
%   - Summary figures and statistical reports
%
% AUTHOR: [Your Name]
% DATE: [Date]
% VERSION: 1.0

clear; close all; clc;

%% ============ CONFIGURATION ============

CONFIG.input_file = "Cage1LLRR_GCaMP_DF_DSS_Day4";  % from previous analysis
CONFIG.output_prefix = "Cage1LLRR_metrics";

% === Fluorescence Analysis ===
CONFIG.fluor.baseline_percentile = 20;      % Baseline fluorescence (20th percentile)
CONFIG.fluor.min_df_threshold = 1.5;        % Minimum ΔF/F for event detection (1.5x baseline)
CONFIG.fluor.min_event_duration_frames = 10; % Minimum event length
CONFIG.fluor.gaussian_filter_sigma = 2;    % Smoothing (pixels)

% === Motion Analysis ===
CONFIG.motion.min_motion_threshold = 10;    % Pixels for significant motion
CONFIG.motion.velocity_window = 5;          % Frames for velocity calculation

% === Spectral Analysis ===
CONFIG.spectral.sample_rate = 30;           % Frames per second (adjust to your camera)
CONFIG.spectral.freq_band_low = 0.1;        % Hz (slow motion)
CONFIG.spectral.freq_band_high = 2;         % Hz (fast muscle contractions)
CONFIG.spectral.nfft = 1024;                % FFT size

% === Correlation Analysis ===
CONFIG.correlation.max_lag_frames = 50;    % Maximum temporal lag for cross-correlation
CONFIG.correlation.min_valid_overlap = 0.7; % Minimum overlap fraction

% === Visualization ===
CONFIG.visualization.show_intermediate = 1;
CONFIG.visualization.save_figures = 1;
CONFIG.visualization.figure_dpi = 150;

%% ============ STEP 1: LOAD PREPROCESSED DATA ============

fprintf('[1/6] Loading preprocessed data...\n');
data = load(CONFIG.input_file);

disp_x = data.disp_field_x;
disp_y = data.disp_field_y;
gcamp_frames = data.video_data_gcamp.frames;
original_config = data.CONFIG;

n_frames = length(disp_x);
frame_rate = original_config.registration.demons_iterations; % Approximate; update if known

fprintf('  Loaded %d frames\n', n_frames);
fprintf('  GCaMP frame size: [%d, %d]\n', size(gcamp_frames, 1), size(gcamp_frames, 2));

%% ============ STEP 2: EXTRACT FLUORESCENCE TIME SERIES ============

fprintf('[2/6] Extracting fluorescence metrics...\n');
[fluor_metrics] = extractFluorescence(gcamp_frames, CONFIG);

fprintf('  Mean fluorescence: %.1f ± %.1f a.u.\n', ...
    mean(fluor_metrics.f_mean), std(fluor_metrics.f_mean));
fprintf('  Mean ΔF/F: %.3f ± %.3f\n', ...
    mean(fluor_metrics.deltaf_f), std(fluor_metrics.deltaf_f));

%% ============ STEP 3: DETECT CALCIUM TRANSIENTS ============

fprintf('[3/6] Detecting calcium transients...\n');
[events, event_stats] = detectTransients(...
    fluor_metrics.deltaf_f, CONFIG);

fprintf('  Detected %d calcium events\n', length(events));
fprintf('  Mean event duration: %.1f frames (%.2f sec)\n', ...
    mean(event_stats.duration_frames), ...
    mean(event_stats.duration_frames) / frame_rate);
fprintf('  Mean event amplitude: %.2f ΔF/F\n', ...
    mean(event_stats.amplitude));

%% ============ STEP 4: ANALYZE MOTION DYNAMICS ============

fprintf('[4/6] Analyzing motion dynamics...\n');
[motion_metrics] = analyzeMotion(disp_x, disp_y, frame_rate, CONFIG);

fprintf('  Total displacement: %.0f pixels\n', motion_metrics.total_displacement);
fprintf('  Mean velocity: %.2f pixels/sec\n', motion_metrics.mean_velocity);
fprintf('  Max velocity: %.2f pixels/sec\n', motion_metrics.max_velocity);
fprintf('  Motion entropy: %.3f (0=periodic, 1=random)\n', ...
    motion_metrics.entropy);

%% ============ STEP 5: SPECTRAL ANALYSIS ============

fprintf('[5/6] Computing spectral properties...\n');
[spectral_metrics] = computeSpectralMetrics(...
    fluor_metrics.deltaf_f, disp_x, disp_y, frame_rate, CONFIG);

fprintf('  Dominant frequency (fluorescence): %.2f Hz\n', ...
    spectral_metrics.fluor_dominant_freq);
fprintf('  Dominant frequency (motion): %.2f Hz\n', ...
    spectral_metrics.motion_dominant_freq);
fprintf('  Power in slow band (%.1f-%.1f Hz): %.2f\n', ...
    CONFIG.spectral.freq_band_low, CONFIG.spectral.freq_band_high, ...
    spectral_metrics.power_slow_band);

%% ============ STEP 6: CORRELATE MOTION & ACTIVITY ============

fprintf('[6/6] Analyzing motion-activity correlations...\n');
[correlation_metrics] = correlateMotionAndActivity(...
    fluor_metrics.deltaf_f, disp_x, disp_y, events, frame_rate, CONFIG);

fprintf('  Pearson correlation (fluorescence vs. total motion): r = %.3f (p = %.1e)\n', ...
    correlation_metrics.r_fluor_motion, ...
    correlation_metrics.p_fluor_motion);
fprintf('  Time lag at max correlation: %.2f sec\n', ...
    correlation_metrics.max_corr_lag_sec);
fprintf('  Fraction of events with preceding motion: %.1f%%\n', ...
    100 * correlation_metrics.events_with_preceding_motion);

%% ============ CONSOLIDATE METRICS ============

fprintf('\nCompiling results...\n');
METRICS.fluor = fluor_metrics;
METRICS.events = event_stats;
METRICS.motion = motion_metrics;
METRICS.spectral = spectral_metrics;
METRICS.correlation = correlation_metrics;
METRICS.config = CONFIG;
METRICS.timestamp = datetime('now');

%% ============ GENERATE VISUALIZATIONS ============

fprintf('Generating figures...\n');
fig1 = visualizeTimeSeries(fluor_metrics, disp_x, disp_y, events, frame_rate);
fig2 = visualizeSpectralAnalysis(spectral_metrics);
fig3 = visualizeCorrelations(correlation_metrics);
fig4 = visualizeSummaryStats(METRICS);

%% ============ GENERATE REPORT ============

fprintf('Generating summary report...\n');
generateSummaryReport(METRICS, CONFIG.output_prefix);

%% ============ SAVE RESULTS ============

fprintf('\nSaving results...\n');
save(sprintf('%s_metrics.mat', CONFIG.output_prefix), 'METRICS', '-v7.3');

% Save figures
if CONFIG.visualization.save_figures
    saveFigures({fig1, fig2, fig3, fig4}, CONFIG.output_prefix);
end

fprintf('Analysis complete! Results saved to %s*\n\n', CONFIG.output_prefix);
displayMetricsSummary(METRICS);
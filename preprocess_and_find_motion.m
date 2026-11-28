%% COLON MOTILITY ANALYSIS PIPELINE
%
% This script processes video data to extract displacement fields and GCaMP
% fluorescence dynamics from colon tissue imaged through a fiber optic probe.
%
% WORKFLOW:
%   1. User defines ROI boundaries by visual inspection
%   2. Load and preprocess video frames (background subtraction, contrast)
%   3. Apply fiber enhancement filter to highlight probe structure
%   4. Compute inter-frame displacement fields using deformable image registration
%   5. Extract GCaMP fluorescence intensity time series
%
% REQUIREMENTS:
%   - Image Processing Toolbox
%   - Custom helper functions in ./helpers/
%
% AUTHOR: [Your Name]
% DATE: [Date]
% VERSION: 1.0

clear; close all; clc;

%% ============ CONFIGURATION ============

% === Input/Output ===
CONFIG.video_file = "D:\DSS\day04\tmc_09_19_18_dd.mp4";
CONFIG.output_file = "Cage1LLRR_GCaMP_DF_DSS_Day4";

% === Animal/Experiment Metadata ===
CONFIG.animal_id = "TMC_09_19_18";
CONFIG.treatment = "DSS";
CONFIG.day = 4;
CONFIG.notes = "Colon imaging, distal region";

% === Video Timing ===
CONFIG.start_time_sec = 20;        % Start offset in seconds
CONFIG.total_duration_sec = 120;   % Total video duration
CONFIG.frame_block_size = 600;     % Frames per block to load

% === ROI Parameters (modify via interactive plot) ===
CONFIG.roi.x_lims = [121, 920];    % X pixel range (column)
CONFIG.roi.y_lims = [401, 1200];   % Y pixel range (row)
CONFIG.roi.test_frame_range = [1000, 1010];  % Frames to view for ROI selection

% === Image Processing Parameters ===
CONFIG.preprocess.bg_gaussian_sigma = [21, 21];     % Background Gaussian blur
CONFIG.preprocess.photobleach_model = 'exp2';        % Exponential decay model
CONFIG.preprocess.rescale_intensity = [0.85, 2.5];  % Contrast stretch limits
CONFIG.preprocess.inpaint_autocorr_threshold = 0.99; % Autocorrelation threshold

% === Fiber Enhancement ===
CONFIG.fiber.thickness = 50;          % Expected fiber thickness (pixels)
CONFIG.fiber.sensitivity = 1000;       % Vesselness sensitivity
CONFIG.fiber.filter_extent = [41, 41]; % Wiener filter size
CONFIG.fiber.visualize = 1;            % Show processing steps

% === Image Registration (Displacement Fields) ===
CONFIG.registration.demons_iterations = 10;
CONFIG.registration.field_smoothing = 3.0;
CONFIG.registration.pyramid_levels = 3;
CONFIG.registration.visualize = 1;

% === GCaMP Post-Processing ===
CONFIG.gcamp.rescale_intensity = [0.5, 10];  % Wider range for fluorescence
CONFIG.gcamp.roi_x = [201, 600];
CONFIG.gcamp.roi_y = [201, 600];

%% ============ STEP 1: LOAD VIDEO & SELECT ROI ============

fprintf('[1/5] Loading video and selecting ROI...\n');
vid_reader = VideoReader(CONFIG.video_file);
n_frames_total = vid_reader.NumFrames;

% Interactive ROI selection
[roi_x, roi_y] = selectROI(vid_reader, CONFIG);
CONFIG.roi.x_lims = roi_x;
CONFIG.roi.y_lims = roi_y;

fprintf('  ROI selected: X=[%d, %d], Y=[%d, %d]\n', ...
    roi_x(1), roi_x(2), roi_y(1), roi_y(2));

%% ============ STEP 2: LOAD & PREPROCESS FRAMES ============

fprintf('[2/5] Loading and preprocessing frames...\n');
video_data = loadAndPreprocessFrames(vid_reader, CONFIG);

fprintf('  Loaded %d frames, size: [%d, %d]\n', ...
    size(video_data.frames, 3), size(video_data.frames, 1), size(video_data.frames, 2));

%% ============ STEP 3: FIBER ENHANCEMENT & MOTION MASK ============

fprintf('[3/5] Applying fiber enhancement filter...\n');
fiber_enhanced = applyFiberEnhancement(video_data.frames, CONFIG);

fprintf('  Fiber enhancement complete\n');

%% ============ STEP 4: COMPUTE DISPLACEMENT FIELDS ============

fprintf('[4/5] Computing inter-frame displacement fields...\n');
[disp_field_x, disp_field_y, reg_frames] = computeDisplacementFields(...
    fiber_enhanced, CONFIG);

fprintf('  Computed displacement for %d frames\n', length(disp_field_x));

% Visualize results
figure('Name', 'Displacement Field Summary');
subplot(1,2,1), plot(disp_field_x, 'b', 'LineWidth', 1.5), hold on
plot(disp_field_y, 'r', 'LineWidth', 1.5)
xlabel('Frame'), ylabel('Total Displacement (pixels)')
legend('X-direction', 'Y-direction')
grid on

subplot(1,2,2), histogram(diff(disp_field_x), 50, 'FaceAlpha', 0.7)
hold on, histogram(diff(disp_field_y), 50, 'FaceAlpha', 0.7)
xlabel('Frame-to-frame displacement (pixels)')
legend('ΔX', 'ΔY')

%% ============ STEP 5: PREPARE GCALMP FLUORESCENCE DATA ============

fprintf('[5/5] Preparing GCaMP fluorescence data...\n');
video_data_gcamp = reloadAndPreprocessFrames(vid_reader, CONFIG);

% Crop to GCaMP ROI
gcamp_roi_x = CONFIG.gcamp.roi_x;
gcamp_roi_y = CONFIG.gcamp.roi_y;
video_data_gcamp.frames = video_data_gcamp.frames(...
    gcamp_roi_y(1):gcamp_roi_y(2), ...
    gcamp_roi_x(1):gcamp_roi_x(2), :);

fprintf('  GCaMP frames cropped to: [%d, %d, %d]\n', ...
    size(video_data_gcamp.frames, 1), ...
    size(video_data_gcamp.frames, 2), ...
    size(video_data_gcamp.frames, 3));

%% ============ SAVE RESULTS ============

fprintf('\nSaving results to: %s.mat\n', CONFIG.output_file);
save(CONFIG.output_file, ...
    'disp_field_x', 'disp_field_y', ...
    'video_data_gcamp', 'CONFIG', ...
    '-v7.3');

fprintf('Analysis complete!\n');
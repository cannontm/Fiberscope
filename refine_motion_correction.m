%% MOTION CORRECTION REFINEMENT PIPELINE
%
% This script performs multi-level image registration refinement:
%   - Identifies and corrects individual frame registration failures
%   - Performs hierarchical block-to-block registration
%   - Applies cascading warps for drift correction across the entire dataset
%   - Executes final cleanup registration pass
%
% WORKFLOW:
%   1. Load previously registered frames and displacement fields
%   2. Preview registration quality and identify problem frames
%   3. Perform targeted re-registration on failed frames
%   4. Compute inter-block registration (major/structural drift)
%   5. Apply cascading warps from multiple registration levels
%   6. Final reference-based refinement pass
%   7. Quality assessment and visualization
%
% REQUIREMENTS:
%   - Image Processing Toolbox
%   - Output from analyze_colon_motility.m
%   - Helper functions in ./helpers/
%
% AUTHOR: [Your Name]
% DATE: [Date]
% VERSION: 1.0

clear; close all; clc;

%% ============ CONFIGURATION ============

% === Input/Output ===
CONFIG.input_file = "Cage1LLRR_GCaMP_DF_DSS_Day16.mat";
CONFIG.output_file = "C1LR_0411_Corrected.mat";

% === Animal/Experiment Metadata ===
CONFIG.animal_id = "Cage1LLRR";
CONFIG.treatment = "DSS";
CONFIG.day = 16;

% === Registration Parameters ===
CONFIG.registration.frame_block_size = 600;        % Frames per registration block
CONFIG.registration.demons_iterations_fine = 500;  % Fine-tuning registrations
CONFIG.registration.demons_iterations_block = 1000; % Block-level registration
CONFIG.registration.demons_iterations_cleanup = 25; % Final cleanup pass
CONFIG.registration.field_smoothing_fine = 5.0;
CONFIG.registration.field_smoothing_block = 1.0;
CONFIG.registration.field_smoothing_cleanup = 3.0;
CONFIG.registration.pyramid_levels = 5;

% === Problem Frame Correction ===
% Specify frames that failed registration in previous step
% Format: frame_indices and number of frames to re-register after each
CONFIG.problem_frames.indices = [16, 36, 496];
CONFIG.problem_frames.n_reregister = [4, 4, 4];

% === Image Intensity Normalization ===
CONFIG.intensity.mask_radius = 80;      % Circular mask radius
CONFIG.intensity.mask_center = 150;     % Mask center
CONFIG.intensity.intensity_min = 18;    % Clipping values
CONFIG.intensity.intensity_max = 50;
CONFIG.intensity.intensity_target_min = 0;
CONFIG.intensity.intensity_target_max = 50;

% === Block Reference Settings ===
CONFIG.block_reference.use_first_block = 1;  % Use block 1 as global reference
CONFIG.block_reference.gaussian_smooth_sigma = [5, 5];
CONFIG.block_reference.intensity_range = [15, 20];  % For block mean normalization

% === Final Cleanup Pass ===
CONFIG.cleanup.block_size_frames = 1200;  % Reference window size
CONFIG.cleanup.ssim_threshold = 0.7;      % Stop if SSIM already high
CONFIG.cleanup.visualize_interval = 5;    % Show result every N frames

% === Quality Control ===
CONFIG.qc.compute_ssim = 1;        % Compute SSIM before/after
CONFIG.qc.compute_metrics = 1;     % Compute drift metrics
CONFIG.qc.visualize_progress = 1;

%% ============ STEP 1: LOAD DATA ============

fprintf('[1/6] Loading preprocessed registration data...\n');
[registration_data] = loadRegistrationData(CONFIG);

fprintf('  Loaded %d frames\n', size(registration_data.frames_registered, 3));
fprintf('  Frame size: [%d, %d]\n', ...
    size(registration_data.frames_registered, 1), ...
    size(registration_data.frames_registered, 2));

%% ============ STEP 2: PREVIEW & IDENTIFY PROBLEM FRAMES ============

fprintf('[2/6] Previewing registration quality...\n');
fprintf('  Run the preview_registration_quality function to identify problem frames\n');
fprintf('  Then update CONFIG.problem_frames.indices and .n_reregister\n\n');

% Interactive preview (comment out after identifying problem frames)
% [problem_frame_list] = previewRegistrationQuality(registration_data, CONFIG);

%% ============ STEP 3: RE-REGISTER PROBLEM FRAMES ============

if ~isempty(CONFIG.problem_frames.indices)
    fprintf('[3/6] Re-registering %d problem frames...\n', ...
        sum(CONFIG.problem_frames.n_reregister));
    
    [registration_data] = reregisterProblemFrames(...
        registration_data, CONFIG);
    
    fprintf('  Problem frame re-registration complete\n');
else
    fprintf('[3/6] No problem frames identified, skipping...\n');
end

%% ============ STEP 4: COMPUTE BLOCK-LEVEL REGISTRATION ============

fprintf('[4/6] Computing inter-block registration (hierarchical alignment)...\n');

[mega_displacement_fields] = computeBlockRegistration(...
    registration_data, CONFIG);

fprintf('  Computed %d block-level displacement fields\n', ...
    size(mega_displacement_fields, 4));

%% ============ STEP 5: APPLY CASCADING WARPS ============

fprintf('[5/6] Applying cascading inter-block warps...\n');

[frames_block_registered] = applyCascadingWarps(...
    registration_data, mega_displacement_fields, CONFIG);

fprintf('  Cascading warps complete\n');

% Quality check
mean_before = mean(registration_data.frames_registered, 3);
mean_after = mean(frames_block_registered, 3);
fprintf('  Mean frame intensity change: %.2f a.u.\n', ...
    mean(abs(mean_after(:) - mean_before(:))));

%% ============ STEP 6: FINAL CLEANUP REGISTRATION ============

fprintf('[6/6] Performing final cleanup registration pass...\n');

[frames_final] = performFinalCleanup(...
    frames_block_registered, CONFIG);

fprintf('  Final cleanup complete\n');

%% ============ QUALITY ASSESSMENT ============

fprintf('\nAssessing registration quality...\n');

% Compute summary statistics
mean_initial = mean(registration_data.frames_registered, 3);
mean_final = mean(frames_final, 3);

fprintf('  Mean intensity (initial): %.1f a.u.\n', mean(mean_initial(:)));
fprintf('  Mean intensity (final):   %.1f a.u.\n', mean(mean_final(:)));
fprintf('  Std dev (initial): %.1f a.u.\n', std(mean_initial(:)));
fprintf('  Std dev (final):   %.1f a.u.\n', std(mean_final(:)));

%% ============ VISUALIZATION ============

fprintf('\nGenerating visualizations...\n');

fig1 = visualizeRegistrationProgression(...
    registration_data.frames_initial, ...
    registration_data.frames_registered, ...
    frames_block_registered, ...
    frames_final);

%% ============ SAVE RESULTS ============

fprintf('\nSaving results to: %s\n', CONFIG.output_file);

save(CONFIG.output_file, ...
    'frames_final', ...
    'mega_displacement_fields', ...
    'frames_block_registered', ...
    'registration_data', ...
    'CONFIG', ...
    '-v7.3');

fprintf('\n✓ Motion correction refinement complete!\n');
fprintf('  Output file: %s\n', CONFIG.output_file);
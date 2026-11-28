# Colon Motility Analysis Pipeline

## Stage 1 Overview
MATLAB-based image analysis pipeline for extracting displacement fields and 
GCaMP fluorescence dynamics from fiber-optic imaging of mouse colon tissue.

## Features
- Interactive ROI selection
- Automated background subtraction and photobleaching correction
- Fiber enhancement filtering (Frangi vesselness)
- Inter-frame image registration (deformable demons algorithm)
- 2D displacement field extraction

## Requirements
- MATLAB R2019b or later
- Image Processing Toolbox

## Installation
1. Clone repository
2. Add to MATLAB path: `addpath(genpath('./motility_analysis'))`
3. Update `CONFIG` section in `analyze_colon_motility.m`

## Usage

```matlab
% Set animal info and file paths in analyze_colon_motility.m
edit analyze_colon_motility.m

% Run analysis
analyze_colon_motility

## Stage 2 Overview
This pipeline performs post-hoc analysis on displacement fields and fluorescence data 
extracted from fiber-optic imaging of mouse colon.

## Features
- Fluorescence time series extraction with ΔF/F normalization
- Calcium transient detection and characterization
- Motion dynamics analysis (velocity, acceleration, entropy)
- Spectral analysis (frequency content of motion and activity)
- Cross-correlation analysis (motion-activity relationships)
- Automated report generation

## Usage

```matlab
analyze_motility_metrics

## Stage 3 Overview

## Overview
Performs multi-level image registration refinement for fiber-optic video data:
- Targeted correction of individual frame registration failures
- Hierarchical block-to-block registration for drift correction
- Cascading warps to handle multi-level misalignments
- Final cleanup pass for residual motion

## Features
- Interactive preview of registration quality
- Problem frame identification and correction
- Hierarchical inter-block registration
- Sophisticated warp cascade algorithm
- Quality metrics (SSIM, displacement magnitude)
- Comprehensive visualization at each stage

## Usage

```matlab
refine_motion_correction

## Stage 4 overview

Comprehensive evaluation of motion correction quality using multiple metrics.

## Features
- Spatial projection comparisons (mean, max, std)
- Frame-to-mean similarity (SSIM) quantification
- Image quality metrics (sharpness, entropy, contrast)
- Temporal stability analysis (drift, frame-to-frame motion)
- Automated quality assessment and recommendations
- Publication-ready visualizations

## Usage

```matlab
evaluate_registration_quality
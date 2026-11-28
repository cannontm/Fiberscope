function fig = visualizeRegistrationProgression(...
    frames_initial, frames_stage1, frames_stage2, frames_final)
    %VISUALIZEREGISTRATIONPROGRESSION Show registration refinement stages
    
    fig = figure('Name', 'Registration Refinement Progression', ...
        'Position', [100, 100, 1400, 1000]);
    
    % Compute summary images
    color_lims = [0, 80];
    
    mean_init = mean(frames_initial, 3);
    mean_s1 = mean(frames_stage1, 3);
    mean_s2 = mean(frames_stage2, 3);
    mean_final = mean(frames_final, 3);
    
    max_init = max(frames_initial, [], 3);
    max_s1 = max(frames_stage1, [], 3);
    max_s2 = max(frames_stage2, [], 3);
    max_final = max(frames_final, [], 3);
    
    % Mean images
    subplot(2,4,1), imagesc(mean_init, color_lims)
    title('Initial Data')
    colorbar
    
    subplot(2,4,2), imagesc(mean_s1, color_lims)
    title('After Fine Tuning')
    colorbar
    
    subplot(2,4,3), imagesc(mean_s2, color_lims)
    title('After Block Registration')
    colorbar
    
    subplot(2,4,4), imagesc(mean_final, color_lims)
    title('After Final Cleanup')
    colorbar
    
    % Max images
    subplot(2,4,5), imagesc(max_init, color_lims)
    title('Initial (Max)')
    colorbar
    
    subplot(2,4,6), imagesc(max_s1, color_lims)
    title('Stage 1 (Max)')
    colorbar
    
    subplot(2,4,7), imagesc(max_s2, color_lims)
    title('Stage 2 (Max)')
    colorbar
    
    subplot(2,4,8), imagesc(max_final, color_lims)
    title('Final (Max)')
    colorbar
end
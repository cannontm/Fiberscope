function [events, event_stats] = detectTransients(deltaf_f, config)
    %DETECTTRANSIENTS Detect calcium transient events from fluorescence trace
    %
    % USAGE:
    %   [events, stats] = detectTransients(deltaf_f, config)
    %
    % DESCRIPTION:
    %   Simple threshold-based event detection with temporal clustering
    %
    % OUTPUTS:
    %   events      - Cell array of event frame ranges {[start, end], ...}
    %   event_stats - Structure with event properties
    
    % Smooth signal for event detection
    deltaf_f_smooth = smoothdata(deltaf_f, 'gaussian', ...
        config.fluor.gaussian_filter_sigma);
    
    % Threshold-based detection
    threshold = config.fluor.min_df_threshold * std(deltaf_f);
    is_active = deltaf_f_smooth > threshold;
    
    % Convert to event boundaries
    is_active_padded = [0; is_active; 0];
    transitions = diff(is_active_padded);
    starts = find(transitions == 1);
    ends = find(transitions == -1) - 1;
    
    % Filter by minimum duration
    min_dur = config.fluor.min_event_duration_frames;
    valid_idx = (ends - starts) >= min_dur;
    
    events = cell(sum(valid_idx), 1);
    event_count = 0;
    for idx = 1:length(starts)
        if valid_idx(idx)
            event_count = event_count + 1;
            events{event_count} = [starts(idx), ends(idx)];
        end
    end
    
    % Compute statistics
    event_stats.n_events = length(events);
    event_stats.duration_frames = cellfun(@(x) x(2) - x(1) + 1, events);
    event_stats.amplitude = zeros(length(events), 1);
    event_stats.peak_time_frame = zeros(length(events), 1);
    
    for event_idx = 1:length(events)
        event_range = events{event_idx}(1):events{event_idx}(2);
        event_data = deltaf_f(event_range);
        event_stats.amplitude(event_idx) = max(event_data);
        [~, peak_idx] = max(event_data);
        event_stats.peak_time_frame(event_idx) = event_range(peak_idx);
    end
    
    event_stats.events = events;
end
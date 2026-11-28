function [registration_data] = loadRegistrationData(config)
    %LOADREGISTRATIONDATA Load previously computed registration results
    %
    % USAGE:
    %   registration_data = loadRegistrationData(config)
    %
    % INPUTS:
    %   config - Configuration structure with input_file path
    %
    % OUTPUTS:
    %   registration_data - Structure containing:
    %       .frames_initial     - Original frames
    %       .frames_registered  - Initial registration output
    %       .displacement_fields - Per-frame displacement fields
    %       .frame_rate         - Acquisition frame rate
    
    if ~isfile(config.input_file)
        error('Input file not found: %s', config.input_file);
    end
    
    % Load saved variables
    data = load(config.input_file);
    
    % Verify required fields
    required_fields = {'regOut2', 'saveFrames', 'totDF'};
    for field = required_fields
        if ~isfield(data, field{1})
            error('Missing required field: %s', field{1});
        end
    end
    
    % Assemble output structure
    registration_data.frames_registered = data.regOut2;
    registration_data.frames_initial = data.saveFrames;
    registration_data.displacement_fields = data.totDF;
    
    % Try to load metadata if available
    if isfield(data, 'fixBlock')
        registration_data.block_size = data.fixBlock;
    else
        registration_data.block_size = config.registration.frame_block_size;
    end
    
    registration_data.n_frames = size(data.regOut2, 3);
    registration_data.frame_height = size(data.regOut2, 1);
    registration_data.frame_width = size(data.regOut2, 2);
    
    fprintf('  Successfully loaded registration data\n');
    fprintf('    Frames: %d, Size: [%d, %d]\n', ...
        registration_data.n_frames, ...
        registration_data.frame_height, ...
        registration_data.frame_width);
end
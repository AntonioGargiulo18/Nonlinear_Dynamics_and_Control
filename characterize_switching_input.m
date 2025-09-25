function [max_value, min_value, switching_frequency] = characterize_switching_input(t, y)
    % Check if t and y are vectors of the same length
    if ~isvector(t) || ~isvector(y) || length(t) ~= length(y)
        error('t and y must be vectors of the same length.');
    end
    
    % Ensure column vectors
    t = t(:);
    y = y(:);
    
    % Calculate max and min values
    max_value = max(y);
    min_value = min(y);
    
    % Calculate switching frequency
    switches = find(diff(y) ~= 0);      % Indices where control input changes
    num_switches = length(switches);   % Total number of switches
    total_time = t(end) - t(1);        % Total duration of the signal
    
    if total_time <= 0
        switching_frequency = 0;
    else
        switching_frequency = num_switches / total_time; % Frequency in Hz
    end
end
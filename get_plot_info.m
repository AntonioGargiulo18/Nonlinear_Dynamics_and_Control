 function plot_info = get_plot_info(variable, sim_info)
%GET_PLOT_INFO Returns plot settings based on variable and simulation info
%   plot_info = get_plot_info(variable, sim_info)
%   variable   - string identifier of the quantity to plot
%   sim_info   - struct with fields indicating control type:
%                .pole_placement, .feedback_linearization, .sliding_mode

% Define human-readable control type labels
control_type = {'Linear Control', 'I/0 FBL', 'Sliding Mode Control', 'I/O FBL with SMC', 'I/O FBL with SMC (tanh)', 'Sliding Mode Control (tanh)'};

% Determine index of current control method
if strcmp(sim_info, 'pole_placement') 
    idx = 1;
elseif strcmp(sim_info, 'feedback_linearization') 
    idx = 2;
elseif strcmp(sim_info, 'sliding_mode')
    idx = 3;
elseif strcmp(sim_info, 'feedback_linearization_with_sliding')
    idx = 4;
elseif strcmp(sim_info, 'feedback_linearization_with_sliding_tanh')
    idx = 5; 
elseif strcmp(sim_info, 'sliding_mode_tanh')
   idx = 6;
else
    % default to Linear Control
    idx = 1;
end
ctrl_label = control_type{idx};

% Base title patterns: will append "with <control>"
switch variable
    %% Errors
    case 'error_nominal'
        plot_info.ylabel = '$e = x - x_d\;[\mathrm{m}]$';
        plot_info.legend = 'nominal plant';
        plot_info.title  = sprintf('Position Error with %s', ctrl_label);
        plot_info.title2 = sprintf('Position Error with %s',plot_info.legend); 

    case 'error_uncertainties'
        plot_info.ylabel = '$e = x - x_d\;[\mathrm{m}]$';
        plot_info.legend = 'uncertain plant';
        plot_info.title  = sprintf('Position Error with %s', ctrl_label);
        plot_info.title2 = sprintf('Position Error with %s',plot_info.legend); 
    case 'error_disturbance'
        plot_info.ylabel = '$e = x - x_d\;[\mathrm{m}]$';
        plot_info.legend = 'with input disturbance';
        plot_info.title  = sprintf('Position Error with %s', ctrl_label);
        plot_info.title2 = sprintf('Position Error %s',plot_info.legend); 
    %% Control Input
    case 'input_nominal'
        plot_info.ylabel = '$u\;[\mathrm{N}]$';
        plot_info.legend = 'nominal plant';
        plot_info.title  = sprintf('Control Input with %s', ctrl_label);
        plot_info.title2 = sprintf('Control Input with %s',plot_info.legend); 
    case 'input_uncertainties'
        plot_info.ylabel = '$u\;[\mathrm{N}]$';
        plot_info.legend = 'uncertain plant';
        plot_info.title  = sprintf('Control Input with %s', ctrl_label);
        plot_info.title2 = sprintf('Control Input with %s',plot_info.legend); 
    case 'input_disturbance'
        plot_info.ylabel = '$u\;[\mathrm{N}]$';
        plot_info.legend = 'with input disturbance';
        plot_info.title  = sprintf('Control Input %s', ctrl_label);
        plot_info.title2 = sprintf('Control Input %s',plot_info.legend); 

    %% State x1 (position)
    case 'x1_nominal'
        plot_info.ylabel = '$x_1\;[\mathrm{m}]$';
        plot_info.legend = 'nominal plant';
        plot_info.title  = sprintf('Position with %s', ctrl_label);
        plot_info.title2 = sprintf('Position with %s',plot_info.legend); 

    case 'x1_uncertainties'
        plot_info.ylabel = '$x_1\;[\mathrm{m}]$';
        plot_info.legend = 'uncertain plant';
        plot_info.title  = sprintf('Position with %s', ctrl_label);
        plot_info.title2 = sprintf('Position with %s',plot_info.legend); 

    case 'x1_disturbance'
        plot_info.ylabel = '$x_1\;[\mathrm{m}]$';
        plot_info.legend = 'with input disturbance';
        plot_info.title  = sprintf('Position with %s', ctrl_label);
        plot_info.title2 = sprintf('Position %s',plot_info.legend); 
    %% State x2 (velocity)
    case 'x2_nominal'
        plot_info.ylabel = '$x_2\;[\mathrm{m/s}]$';
        plot_info.legend = 'nominal plant';
        plot_info.title  = sprintf('Velocity with %s', ctrl_label);
        plot_info.title2 = sprintf('Velocity with %s',plot_info.legend); 
    case 'x2_uncertainties'
        plot_info.ylabel = '$x_2\;[\mathrm{m/s}]$';
        plot_info.legend = 'uncertain plant';
        plot_info.title  = sprintf('Velocity with %s', ctrl_label);
        plot_info.title2 = sprintf('Velocity with %s',plot_info.legend); 
    case 'x2_disturbance'
        plot_info.ylabel = '$x_2\;[\mathrm{m/s}]$';
        plot_info.legend = 'with input disturbance';
        plot_info.title  = sprintf('Velocity with %s', ctrl_label);
        plot_info.title2 = sprintf('Velocity %s',plot_info.legend); 
    otherwise
        error('Unknown variable: %s', variable);
end
end

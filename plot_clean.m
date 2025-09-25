function hfig = plot_clean(x, Y, x_label, y_label, plot_title, legend_labels, line_styles, line_colors, flag_save, fname)
% PLOT_CLEAN Creates and saves a LaTeX‑styled plot of one or more data series
%   hfig = plot_clean(x, Y, x_label, y_label, plot_title, legend_labels,
%                     line_styles, line_colors, flag_save, fname)
%
% Inputs:
%   x              - vector of x-values (1×N or N×1)
%   Y              - data series (numeric N×M matrix or cell array of vectors)
%   x_label        - label for x-axis (LaTeX string)
%   y_label        - label for y-axis (LaTeX string)
%   plot_title     - title (LaTeX string), set [] to skip
%   legend_labels  - cell array of M LaTeX legend strings, [] to skip
%   line_styles    - optional cell array of M line style strings {'-','--',...}
%   line_colors    - optional cell array of M RGB vectors {[r g b],...}
%   flag_save      - boolean, true to save figure
%   fname          - base filename (without extension)
%
% Outputs:
%   hfig           - figure handle

% Default style parameters
picturewidth = 20+8; % set this parameter and keep it forever
hw_ratio = 0.65; % feel free to play with this ratio

font_size  = 19;
line_width = 2+0.5;

% Validate line_styles and line_colors inputs
if nargin < 7 || isempty(line_styles)
    % default to solid for each series
    if isnumeric(Y)
        numSeries = size(Y,2);
    else
        numSeries = numel(Y);
    end
    line_styles = repmat({'-'},1,numSeries);
end
if nargin < 8 || isempty(line_colors)
    line_colors = {[0,0.2,0.6], [0.85,0.33,0.1], [0.2,0.6,0.3], [0.5,0.5,0.5]};
end

% Prepare dataCell
if isnumeric(Y)
    dataCell = arrayfun(@(i) Y(:,i), 1:size(Y,2), 'UniformOutput', false);
else
    dataCell = Y;
end
numSeries = numel(dataCell);

% Prepare dataCell
if isnumeric(Y)
    dataCell_time = arrayfun(@(i) x(:,i), 1:size(x,2), 'UniformOutput', false);
else
    dataCell_time = x;
end

% Create figure
hfig = figure;%('Units','centimeters','Position',[3 3 width_cm height_cm],'Color','w');
hold on;

% Plot each series with style and color
for k = 1:numSeries
    style = line_styles{min(k,numel(line_styles))};
    color = line_colors{min(k,numel(line_colors))};
    plot(dataCell_time{k}, dataCell{k}, 'LineWidth',line_width, 'LineStyle',style, 'Color',color, 'DisplayName',legend_labels{k});
    xlim([0 10])
end
legend show; 
% Labels and title
xlabel(x_label, 'Interpreter','latex');
ylabel(y_label, 'Interpreter','latex');
if ~isempty(plot_title)
    title(plot_title, 'Interpreter','latex');
end

% Legend with LaTeX interpreter
% if ~isempty(legend_labels)
%     % Convert string array to cell array if necessary
%     if isstring(legend_labels)
%         legend_labels = cellstr(legend_labels);
%     end
%     % Create legend with interpreter set
%     legend(legend_labels, 'Interpreter','latex', 'Location','best', 'FontSize',font_size, 'Box','off');
% end

set(findall(hfig,'-property','FontSize'),'FontSize',font_size) % adjust fontsize to your document

set(findall(hfig,'-property','Box'),'Box','off') % optional
set(findall(hfig,'-property','Interpreter'),'Interpreter','latex') 
set(findall(hfig,'-property','TickLabelInterpreter'),'TickLabelInterpreter','latex')
set(hfig,'Units','centimeters','Position',[3 3 picturewidth hw_ratio*picturewidth])



% Axes formatting
ax = gca;
set(ax, 'FontSize',font_size, 'TickLabelInterpreter','latex', 'Box','off');
grid on;
ax.GridColor = [0.6 0.6 0.6];
ax.GridAlpha = 0.5;          % Fully opaque
%ax.LineWidth = 1.2;          % Thicker grid lines

% Save if requested
if flag_save
    exportgraphics(hfig, [fname '.pdf'], 'ContentType','vector');
    %exportgraphics(hfig, [fname '.png'], 'ContentType','vector');
    %exportgraphics(hfig, [fname '.svg'], 'ContentType','vector');  % <-- added this line
    print(hfig, [fname '.svg'], '-dsvg');
end
end

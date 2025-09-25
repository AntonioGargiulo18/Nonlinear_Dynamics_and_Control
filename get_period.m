function [T_mean] = get_period(t,y)

[~,locs] = findpeaks(y);  
periods = diff(t(locs));        % vector of cycle‐to‐cycle times  
T_mean  = mean(periods);         % your estimate of the period  

end
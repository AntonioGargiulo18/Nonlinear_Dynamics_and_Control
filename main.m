% NOMINAL PARAMETERS OF THE PLANT

m = 2;      %[kg]
k1 = 1.5;   %[N/m]  
k2 = 1;     %[N/m]
b = 0.8;    %[kg/s]

A = [0  1; -k1/m -b/m];
B = [0; 1/m];
C = [1 0];
D = 0;

% Reference
xd=0.2; 
dist_amp = 0.3*xd; 
dist_freq = 3; 

%% POLE PLACEMENT

%Controllability matrix
Contr = ctrb(A,B)

A_aug = [A [0;0]; -C 0]; 
B_aug = [B ; 0]; 
C_aug = [eye(3,3)]; 
Ccontr_aug = ctrb ([A [0;0]; -C 0], [B;0])
%specified sovraelongation 
PO=10;
%specified settling time
Ta=2-0.6;
%poles calculation
zita=abs(log(PO/100))/sqrt(pi^2+log(PO/100)^2);
omegan=4/(zita*Ta);
p1=-(zita*omegan)+i*(zita*omegan*sqrt(1-zita^2));
p2=-(zita*omegan)-i*(zita*omegan*sqrt(1-zita^2));
p3 = 10*real(p2); 

%gain
K=place(A_aug,B_aug, [p1 p2 p3]);

%% I/O FBL
% put \ddot y = v in state space form and use pole placement for the error
% dynamics, e=y-y_d
A_fl = [0 1; 0 0]; 
B_fl = [0;1]; 
p1_fl=-(zita*omegan)+i*(zita*omegan*sqrt(1-zita^2));
p2_fl=-(zita*omegan)-i*(zita*omegan*sqrt(1-zita^2));
K_fl = place(A_fl, B_fl, [p1_fl p2_fl]);
%% SLIDING PARAMETERS
% Common parameters
p1_sl = 1; 
p2_sl = 0.28; %original 0.28 for both - then we tried *0.5 first for fbl+slm
relay_plus = 0.05*0.6; %Diminish this to diminish the amplitude of the oscillations 
relay_minus = -0.05*0.6;
phi_fbl_w_slm = 1e-2; % For tanh as boundary layer

% Sliding Mode Controller
k_sl=5*1.4;

% FBL + SLIDING
k_fbl_sl = (5*1.4); 


%% PLOT
sim_pole_placement  = sim('pole_placement_def');
sim_fbl             = sim('feedback_linearization');
sim_slm             = sim('sliding_mode');  
sim_fbl_w_slm       = sim("feedback_linearization_w_sliding"); 
sim_fbl_w_slm_tanh  = sim("feedback_linearization_w_sliding_tanh"); 
sim_slm_tanh        = sim("sliding_mode_w_tanh"); 

sim_w = cell(6,1);
sim_w {1} = sim_pole_placement; 
sim_w {2} = sim_fbl; 
sim_w {3} = sim_slm; 
sim_w {4} = sim_fbl_w_slm; 
sim_w {5} = sim_fbl_w_slm_tanh; 
sim_w {6} = sim_slm_tanh; 



sim_w{1}.info  = 'pole_placement'; 
sim_w{2}.info  = 'feedback_linearization'; 
sim_w{3}.info  = 'sliding_mode'; 
sim_w{4}.info  = 'feedback_linearization_with_sliding'; 
sim_w{5}.info  = 'feedback_linearization_with_sliding_tanh'; 
sim_w{6}.info  = 'sliding_mode_tanh'; 

for ii=1:6
sim_w{ii}.info_response = struct();
end

variables = {'error_disturbance';
    'error_nominal'      ;
    'error_uncertainties';
    'input_disturbance'  ;
    'input_nominal'      ;
    'input_uncertainties';
    
    'x1_disturbance'     ;
    'x1_nominal'         ;
    'x1_uncertainties'   ;
    'x2_disturbance'     ;
    'x2_nominal'         ;
    'x2_uncertainties'   ;}; 


n_var = size(variables,1); 

nominal = {'x1', 'x2', 'error', 'input'}; 
comp = { 'disturbance', 'uncertainties' }; 


% Robustness of each controller with respect itself
kk=5
for jj=1:4 %all the nominal
    
        plot_info1 = get_plot_info (strcat(nominal{jj},'_nominal'),sim_w{kk}.info); 

        for ii=1:2 %number of comparisons to do with the previous nominal
            plot_info2 = get_plot_info (strcat(nominal{jj},'_',comp{ii}),sim_w{kk}.info); 
    
            t1 = sim_w{kk}.get('tout'); 
            t2 = sim_w{kk}.get('tout'); 
            
            y1 = sim_w{kk}.get(strcat(nominal{jj},'_nominal')).signals.values;
            y2 = sim_w{kk}.get(strcat(nominal{jj},'_',comp{ii})).signals.values;
    
             if kk==3 || kk==4 || kk==5 || kk==6
                 y1 = squeeze(y1);
                 y2 = squeeze(y2);
             end
            plot_clean({t1,t2}, {y1,y2}, '$t$ [s]', {plot_info1.ylabel}, plot_info1.title, {plot_info1.legend, plot_info2.legend}, {'-','--'}, {[0, 0.2, 0.6],[0.85, 0.33, 0.10]}, 1, strcat(sim_w{kk}.info,'_',nominal{jj},'_nominal_vs_',comp{ii}))
         %strcat(sim_w{kk}.info,'_',nominal{jj},'_nominal_vs_',comp{ii})
        end
end


% Plot a single controller 
jj=1
for ii=1:n_var 
        plot_info = get_plot_info (variables{ii},sim_w{jj}.info);

        t = sim_w{jj}.get('tout'); 
        y = sim_w{jj}.get(variables{ii}).signals.values;
        
        % Sliding solutions
         if jj==1 || jj==4 || jj==5 || jj==6
            y = squeeze(y);
            % Calculate input switching frequency of sliding mode
            % controllers
            if ismember(variables{ii}, {'input_nominal', 'input_disturbance', 'input_uncertainties'})
                [max_val,min_val,switching_freq] = characterize_switching_input(t,y);
                sim_w{jj}.info_response.(variables{ii}).max_val = max_val; 
                sim_w{jj}.info_response.(variables{ii}).min_val = min_val; 
                sim_w{jj}.info_response.(variables{ii}).switching_freq = switching_freq; 
            end
         end
        
        if ismember(variables{ii}, {'x1_nominal', 'x1_disturbance', 'x1_uncertainties'})
            
            sim_w{jj}.info_response.(variables{ii}) = stepinfo(y,t,'SettlingTimeTreshold',0.01);
            sim_w{jj}.info_response.(variables{ii}).e_steady_sate = xd-y(end); 
        end
        %if ismember(variables{ii}, {'input_nominal'})
            plot_clean(t, y, '$t$ [s]', plot_info.ylabel, plot_info.title, {plot_info.legend}, {'-'}, {[0, 0.2, 0.6]}, 0, strcat(sim_w{jj}.info,'_',variables{ii}));
        %end

end


% Comparisons


for ii=1:n_var
   
        plot_info1 = get_plot_info (variables{ii},sim_w{1}.info); % PP
        plot_info2 = get_plot_info (variables{ii},sim_w{2}.info); % FBL
        plot_info3 = get_plot_info (variables{ii},sim_w{5}.info); % FBL + SLM
        plot_info4 = get_plot_info (variables{ii},sim_w{6}.info); % SLM
        
        t1 = sim_w{1}.get('tout'); 
        t2 = sim_w{2}.get('tout');
        t3 = sim_w{5}.get('tout');
        t4 = sim_w{6}.get('tout');


        y1 = sim_w{1}.get(variables{ii}).signals.values;
        y2 = sim_w{2}.get(variables{ii}).signals.values;
        y3 = squeeze(sim_w{5}.get(variables{ii}).signals.values);
        y4 = squeeze(sim_w{6}.get(variables{ii}).signals.values);
        
        plot_clean({t1,t2,t3,t4}, {y1,y2,y3,y4}, '$t$ [s]', plot_info1.ylabel, plot_info1.title2, {'Pole Placement', 'I/O FBL', 'I/O FBL + SLMC', 'Sliding Mode Control'}, {'-', '-.', '--', ':' }, {'b', 'r', 'k','m'}, 1, strcat(sim_w{jj}.info,'_',variables{ii}))
   
end



%% pplane

% case b=0
A_pp = [0 1; -0.75 0]; 
B_pp = [0; 0]; 
C_pp = [1  0; 0 1]; 
D_pp = [0; 0]; 

sys_center = ss(A_pp,B_pp,C_pp,D_pp); 

x0 = [0.5; 0.5]; 
t_sys = 0:0.1:10; 
[y_ss, t_out, x_ss] = initial(sys_center, x0, t_sys);


% ppdata1 is for x0=[1.5,1.5]
figure; 
plot (t_out,y_ss(:,1), 'DisplayName', 'Linearized'); 
hold on; 
plot (ppdata1.t, ppdata1.x1, 'DisplayName', 'Nonlinear'); 
xlim([0 20]); 
title('Position evolution of linear and nonlinear system');
legend show; 


 
plot_clean({t_out, ppdata2.t}, {y_ss(:,1), ppdata2.x1}, '$t$ [s]', '$x_1\;[\mathrm{m}]$', 'Position of linear and nonlinear system ($b=0$) for $x_0=[0.5 \ 0.5]$', {'Linearized', 'Nonlinear'}, {'-'}, {'b','r'}, 1, 'phase_plane_x1_linVsNl_x0_0_5_0_5')


% Calculate period
T_lin = get_period(t_sys,y_ss(:,1)); 
T_nl  = get_period(ppdata2.t,ppdata2.x1);



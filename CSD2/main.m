%% main
% NOTE: can replace nonlinear with linear model to test if it works
% basically just plug in the linearized model A,B,C,D
% question: if we only care about x,y,z states, what reference for the
% other states? like does it even matter?
% Mg added in b/c linearized accounts for u = Mg + thurst = 0
%% 1. linearize model
clearvars;
close all;
clc;
params;

bL = parameter.b * parameter.L;
Lk = parameter.L * parameter.k;
b = parameter.b;
k = parameter.k;
u2omega = [bL  2*b     0   Lk;
    bL    0   2*b  -Lk;
    bL -2*b     0   Lk;
    bL    0  -2*b  -Lk];
u2omega = u2omega * (1/(4*parameter.b*parameter.k*parameter.L));

omega2u = [ k  k   k   k;
    Lk  0 -Lk   0;
    0 Lk   0 -Lk;
    b -b   b  -b];

% compensation same dimensions as u
% ie on Ku (dimensions of 4,4 * 4,1) since Bku is 14x1 (14x4 4,4 4,1)
gravity_compensation = zeros(4,1);
gravity_compensation(1) = parameter.M * parameter.g;

U = [parameter.M*parameter.g; 0; 0; 0]; %linearized about this U
X0 = zeros(14,1);
X = X0;
zeta  = X(1:3); % x,y,z - inertial frames
dzeta = X(4:6); % dx, dy, dz
eta = X(7:9);   % roll pitch yaw - euler angle 
nu = X(10:12);  % angular rates
alpha = X(13);  % pendulum angle
dalpha = X(14); % pendulum angular velocity
mdl = 'csd_linear_simulink';
io=getlinio(mdl);
linSys = linearize(mdl,io);
[A,B,C,D] = ssdata(linSys);

A_lin = A;
B_lin = B;
C_lin = C;
D_lin = D;

%% 2. Actuators
% we control u inputs
% but u is controlled by w
% so we find u we want, calculate w for actuator input
% then convert back to u so update the states
% NOTE: all omegas here are omega squared!
bL = parameter.b * parameter.L;
Lk = parameter.L * parameter.k;
u2omega = [bL  2*b     0   Lk;
           bL    0   2*b  -Lk;
           bL -2*b     0   Lk;
           bL    0  -2*b  -Lk];
u2omega = u2omega * (1/(4*parameter.b*parameter.k*parameter.L));

omega2u = [ k  k   k   k;
           Lk  0 -Lk   0;
            0 Lk   0 -Lk;
            b -b   b  -b];
%% 2. LQR control via Bryson's Rule
% state deviation
% values <1 have issues for some reason

x_deviation = 1; % inertial position
y_deviation = 1;
z_deviation = 1; 
dx_deviation = 5; % inertial velocity
dy_deviation = 5;
dz_deviation = 5;
phi_deviation = 3; % yaw, pitch etc
theta_deviation = 3;
psi_deviation = 3;
p_deviation = 3; % angular velocity
q_deviation = 3;
r_deviation = 3;
alpha_deviation = 1; % pendulum
dalpha_deviation = 3;

% one that kinda works
% x_deviation = 1; % inertial position
% y_deviation = 1;
% z_deviation = 1; 
% dx_deviation = 5; % inertial velocity
% dy_deviation = 5;
% dz_deviation = 5;
% phi_deviation = 3; % yaw, pitch etc
% theta_deviation = 3;
% psi_deviation = 3;
% p_deviation = 3; % angular velocity
% q_deviation = 3;
% r_deviation = 3;
% alpha_deviation = 1; % pendulum
% dalpha_deviation = 3;


% 1. controller works with perfect observer
% 2. now what if imperfect observer - it fails so that might be the issue
% gravity compensator for some reason makes observer works
% gravity compensator is used as the based uT to hover
% we lineraize about that ie uT = gravity + linearTerm
% so it also needs to go to the observer 
% 3. now switching to a nonlinear model it just falls
% this seems like a gravity compensator thing
% notice how only z direction fails (notice stuff like this)
% we are trying to isolate issues
% 4. 
state_limits = [x_deviation;
                y_deviation;
                z_deviation;
                dx_deviation;
                dy_deviation;
                dz_deviation;
                phi_deviation;
                theta_deviation;
                psi_deviation;
                p_deviation;
                q_deviation;
                r_deviation;
                alpha_deviation;
                dalpha_deviation];

% input matrix
offset = parameter.omega_max * 0;
u1_deviation = parameter.omega_max - offset;
u2_deviation = parameter.omega_max - offset;
u3_deviation = parameter.omega_max - offset;
u4_deviation = parameter.omega_max - offset;
input_limits = [u1_deviation^2;
                u2_deviation^2;
                u3_deviation^2;
                u4_deviation^2]; % larger value here, more accurate?
% LQR values
Q = diag(1 ./ (state_limits.^2));
R = diag(1 ./ (input_limits.^2));

[controller_gain, controller_solution, controller_poles] = lqr(A,B,Q,R);
K = controller_gain;
S = controller_solution;
P = controller_poles;

A_cl = A - B*K;
% closedLoopPoles = eig(A_cl);
% closedLoopSystem = ss(A_cl, B, C, D);
% disp(rank(ctrb(A,B)));


%% 2. Observer
% observable states are zeta, and eta (x,y,z phi, theta, psi)
C = zeros(6,14); % Cx = (6,14) * (14,1)
C([1:6], [1:3, 7:9]) = eye(6); % rows, columns
D = 0;
% disp(rank(obsv(A,C)));
observer_poles = 2 * real(controller_poles);
observerGain = place(A', C', observer_poles)';
L = observerGain;
% eig(A-L*C)

%% 3. Discretize

%% 4. Simulation
open_system('csd_drone_simulation_simulink');
out = sim('csd_drone_simulation_simulink.slx');
dronePendulumSimulation(out.states, out.t, parameter);
% dronePendulumSimulation2(out.states, out.t, parameter);

% if sim == 1
%     open_system('csd_drone_simulation_simulink');
%     out = sim('csd_drone_simulation_simulink.slx');
%     dronePendulumSimulation(out.states, out.t, parameter);
% end
% smallest value of alpha at which you would reject it or something
% inputs
% x - input states (14x1) as per page 278
% u - input (4x1) as per page 178
% p - parameter parameter
% outputs
% xdot - internal states
% NOTE: under symbols, type column, left click on the thing then select parameter
% variable
% NOTE: when making simulink thing, make sure that the initial conditions
% and inputs are of the expected dimensions
% in simulink, i fi have a matlab function block that is a nonlinear system with states being say 10 element vector and input being say 4 elements and I try to linearize it, how should the function look like show the example
% q: what might cause A matrix to be 4x4 is it the argument order?
% tried making the model easier and still wrong dimensions - isolate issues
% but the integrator only sees 4 outputs or osmething
% comparing to jacobo, missing factor of 2 in state 14, and negative sign
% state 6
% so for state 14 aka ddalpha the equation is off probably error from
% still negative sign differs so ask how he derived it
% textbook
function Xdot = nonlinear(X, U, parameter)
% pg 278 
    % if linear then can separate into Ax+Bu else f(x,u)
    % dzeta = ddzeta
    % ddzeta = 
    % deta - eta is the n looking letter  
    % dnu - nu is the v looking letter
    % dalpha
    % ddalpha

    % f(X,u) - X information
    % 0. unpack groups of states
    zeta  = X(1:3); % x,y,z - inertial frames
    dzeta = X(4:6); % dx, dy, dz
    eta = X(7:9);   % roll pitch yaw - euler angle 
    nu = X(10:12);  % angular rates
    alpha = X(13);  % pendulum angle
    dalpha = X(14); % pendulum angular velocity
    
    % 1.1 unpack all states
    x = zeta(1);
    y = zeta(2);
    z = zeta(3);
    dx = dzeta(1);
    dy = dzeta(2);
    dz = dzeta(3);
    phi = eta(1);
    theta = eta(2);
    psi = eta(3);
    p = nu(1);
    q = nu(2);
    r = nu(3);
    alpha = alpha;
    dalpha = dalpha;
    
    % 1.2 unpacking inputs
    % defining thrust states
    % 4 motors, controlling yaw, pitch and roll + total
    uT = U(1);
    uphi = U(2);
    utheta = U(3);
    upsi = U(4);
    
    % 2. helper variables
    c_alpha = cos(alpha);
    s_alpha = sin(alpha);
    c_psi = cos(psi);
    s_psi = sin(psi);
    c_theta = cos(theta);
    s_theta = sin(theta);
    c_phi = cos(phi);
    s_phi = sin(phi);
    F_x = ((c_psi * s_theta * c_phi) + (s_psi * s_phi)) * uT;
    F_y = ((s_psi * s_theta * c_phi) - (c_psi * s_phi)) * uT;
    F_z = c_theta * c_phi * uT;
    F_T = 0;

    % 3. computing output states (dX)
    dx = dx;
    dy = dy;
    dz = dz;

    ddx = (parameter.m+parameter.m_p*(c_alpha^2))*(F_x-(parameter.k_D*dx));
    ddx = ddx - (parameter.m_p*s_alpha*c_alpha)*(F_z-(parameter.k_D*dz));
    ddx = ddx + (parameter.m*parameter.m_p*parameter.l*(dalpha^2)*s_alpha);
    ddx = ddx / (parameter.m*parameter.M); % 15.20
    ddy = (F_y - (parameter.k_D*dy)) / parameter.m; %15.19b
    ddz = (parameter.m + (parameter.m_p*(s_alpha^2)))*(F_z-(parameter.k_D*dz));
    ddz = ddz - (parameter.m_p*s_alpha*c_alpha*(F_x-parameter.k_D*dx));
    ddz = ddz + (parameter.m*parameter.m_p*parameter.l*(dalpha^2)*c_alpha);
    ddz = ddz / (parameter.m*parameter.M);
    ddz = ddz - parameter.g; % 15.21
    
    dphi = p + (q*sin(phi)*tan(theta)) + (r*cos(phi)*tan(theta)); %15.4
    dtheta = q*cos(phi) - r*sin(phi);
    dpsi = (q*sin(phi)/cos(theta)) + (r*cos(phi)/cos(theta));
    
    dp = ((parameter.I_yy-parameter.I_zz)/(parameter.I_xx))*q*r; 
    dp = dp + (uphi / parameter.I_xx); %15.12
    dq = ((parameter.I_zz-parameter.I_xx)/(parameter.I_yy))*p*r;
    dq = dq + (utheta / parameter.I_yy);
    dr = ((parameter.I_xx-parameter.I_yy)/(parameter.I_zz))*p*q;
    dr = dr + (upsi / parameter.I_zz);
    dalpha = dalpha;
    ddalpha = ((ddx*c_alpha)-(ddz*s_alpha)+(parameter.g*s_alpha))/(parameter.l);
    % ddalpha = ((-F_x*c_alpha)+(F_z*s_alpha)+(parameter.k_D*dx*c_alpha)-(parameter.k_D*dz*s_alpha));
    % ddalpha = ddalpha / parameter.M;
    
    % 4. returning output states
    Xdot = zeros(14,1);
    Xdot(1) = dx;
    Xdot(2) = dy;
    Xdot(3) = dz;
    Xdot(4) = ddx;
    Xdot(5) = ddy;
    Xdot(6) = ddz;
    Xdot(7) = dphi;
    Xdot(8) = dtheta;
    Xdot(9) = dpsi;
    Xdot(10) = dp;
    Xdot(11) = dq;
    Xdot(12) = dr;
    Xdot(13) = dalpha;
    Xdot(14) = ddalpha;
end
% function derivs = drone(states, inputs, parameter)
% 
% xd    = states(4:6);  
% phi   = states(7); 
% theta = states(8); 
% psi   = states(9);
% nu    = states(10:12); 
% al    = states(13); 
% ald   = states(14);
% uT    = inputs(1);  
% tau   = inputs(2:4);
% M     = parameter.m + parameter.m_p;
% 
% F  = Rot(psi,theta,phi)*[0;0;uT];                       % thrust in inertial frame
% c = cos(al); 
% s = sin(al);
% 
% Minv = [parameter.m+parameter.m_p*c^2, -parameter.m_p*s*c; -parameter.m_p*s*c, parameter.m+parameter.m_p*s^2]/(parameter.m*M);
% 
% acc = Minv*([F(1);F(3)] - parameter.k_D*[xd(1);xd(3)] + parameter.m_p*(parameter.l*ald^2 - parameter.g*c)*[s;c] + [0;-parameter.m*parameter.g]);
% xdd = [acc(1); (F(2)-parameter.k_D*xd(2))/parameter.m; acc(2)];
% add = (-xdd(1)*c + xdd(3)*s + parameter.g*s)/parameter.l;            
% 
% I = diag([parameter.I_xx parameter.I_yy parameter.I_zz]);
% nud    = I\(tau - cross(nu, I*nu));
% etadot = Winv(theta,phi)*nu;
% 
% derivs = [xd; xdd; etadot; nud; ald; add];
% end
% 
% function R = Rot(psi,th,ph)
% Rz=[cos(psi) -sin(psi) 0; sin(psi) cos(psi) 0; 0 0 1];
% Ry=[cos(th) 0 sin(th); 0 1 0; -sin(th) 0 cos(th)];
% Rx=[1 0 0; 0 cos(ph) -sin(ph); 0 sin(ph) cos(ph)];
% R=Rz*Ry*Rx;
% end
% 
% function Wi = Winv(th,ph)
% Wi=[1 sin(ph)*tan(th) cos(ph)*tan(th); 0 cos(ph) -sin(ph); 0 sin(ph)/cos(th) cos(ph)/cos(th)];
% end
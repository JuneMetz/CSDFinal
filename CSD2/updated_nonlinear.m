% EDL final
function Xdot = updated_nonlinear(X, U, parameter)

xi = X(1:3);
xidot = X(4:6);
eta = X(7:9);
nu = X(10:12);
alpha = X(13);
alpha_dot = X(14);

Ixx = parameter.I_xx;
Iyy = parameter.I_yy;
Izz = parameter.I_zz;
l = parameter.l;
k_D = parameter.k_D;
m = parameter.m;
m_p = parameter.m_p;
g = parameter.g;

u_T = U(1);
tau_B = U(2:4);

Mg = @(alpha,m_p,m) [m_p.*sin(alpha).*cos(alpha); 0; m+m_p.*cos(alpha).*cos(alpha)];
A_tinv = @(alpha,m_p,m,l) [-cos(alpha)./(l.*(m+m_p)) 0 sin(alpha)./(l.*(m+m_p))];
P_tinv = @(alpha,m_p,m) [(m+m_p.*cos(alpha).*cos(alpha))./(m.*(m+m_p)) 0 -m_p.*sin(alpha).*cos(alpha)./(m.*(m+m_p)); 0 1./m 0; -m_p.*sin(alpha).*cos(alpha)./(m.*(m+m_p)) 0 (m+m_p.*sin(alpha).*sin(alpha))./(m.*(m+m_p))];
R3 = @(eta) [cos(eta(1)).*sin(eta(2)).*cos(eta(3))+sin(eta(3)).*sin(eta(1)); sin(eta(3)).*sin(eta(2)).*cos(eta(1))-cos(eta(3)).*sin(eta(1));cos(eta(2)).*cos(eta(1))];
Winv = @(eta) [1 sin(eta(1)).*tan(eta(2)) cos(eta(1)).*tan(eta(2)); 0 cos(eta(1)) -sin(eta(1)); 0 sin(eta(1))./cos(eta(2)) cos(eta(1))./cos(eta(2))];
In = @(Ixx,Iyy,Izz) [Ixx 0 0; 0 Iyy 0; 0 0 Izz];
Ininv = @(Ixx,Iyy,Izz) [1./Ixx 0 0; 0 1./Iyy 0; 0 0 1./Izz];
c = @(alpha,alphadot) alphadot.*alphadot.*[sin(alpha); 0; cos(alpha)];

skew3 = @(v) [0 -v(3) v(2);v(3) 0 -v(1);-v(2) v(1) 0];

Auto = @(xi, xidot, eta, nu, alpha, alphadot,Ixx,Iyy,Izz,l,k_D,m,m_p,g) [xidot; P_tinv(alpha,m_p,m)*(-k_D.*xidot+m_p.*l.*c(alpha,alphadot)-g.*Mg(alpha,m_p,m)+g.*(m+m_p).*R3(eta));Winv(eta)*nu;Ininv(Ixx,Iyy,Izz)*skew3(nu)*In(Ixx,Iyy,Izz)*nu;alphadot;A_tinv(alpha,m_p,m,l)*(g.*(m+m_p).*R3(eta)-k_D.*xidot)];
Force = @(xi, xidot, eta, nu, alpha, alphadot,Ixx,Iyy,Izz,l,k_D,m,m_p,g) [zeros(3,4); P_tinv(alpha,m_p,m)*R3(eta) zeros(3,3); zeros(3,4); zeros(3,1) Ininv(Ixx,Iyy,Izz); zeros(1,4); A_tinv(alpha,m_p,m,l)*R3(eta) zeros(1,3)];
Sys = @(xi, xidot, eta, nu, alpha, alphadot,Ixx,Iyy,Izz,l,k_D,m,m_p,g,u_T,tau_B) Auto(xi, xidot, eta, nu, alpha, alphadot,Ixx,Iyy,Izz,l,k_D,m,m_p,g) + Force(xi, xidot, eta, nu, alpha, alphadot,Ixx,Iyy,Izz,l,k_D,m,m_p,g)*[u_T; tau_B];

Xdot = Sys(xi,xidot,eta,nu,alpha,alpha_dot,Ixx,Iyy,Izz,l,k_D,m,m_p,g,u_T,tau_B);

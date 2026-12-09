% inputs
% x - input states (14x1) as per page 278
% u - input (4x1) as per page 178
% p - parameter parameter
% outputs
% xdot - internal states
% only differnece with jacobo is the -sign on a_alphav which is row 14 col
% 4
function Xdot = linear(X, U, parameter)
    % pg 279
    % 1. defining helper variables
    I_3 = eye(3);
    O_33 = zeros(3,3);
    O_13 = zeros(1,3);
    O_31 = zeros(3,1);
    O_34 = zeros(3,4);
    O_24 = zeros(2,4);

    A_vv = (-parameter.k_D/parameter.m) .* eye(3);
    A_vn = [0 1 0;
            -1 0 0;
             0 0 0];
    A_vn = (parameter.M*parameter.g/parameter.m) .* A_vn; 
    A_valpha = [-parameter.m_p*parameter.g/parameter.m;
                0;
                0];
    a_alphav = [(-parameter.k_D/(parameter.M*parameter.l)) 0 0];
    a_alphan = [0 (-parameter.g/parameter.l) 0];

    B_v = [0     0 0 0;
           0     0 0 0;
           1/parameter.M 0 0 0];
    B_eta = [0 1/parameter.I_xx    0        0;
             0     0    1/parameter.I_yy    0;
             0     0       0       1/parameter.I_zz];
    % A matrix
A = [O_33 I_3 O_33 O_33 O_31 O_31;
    O_33 A_vv A_vn O_33 A_valpha O_31;
    O_33 O_33 O_33 I_3 O_31 O_31;
    O_33 O_33 O_33 O_33 O_31 O_31;
    O_13 O_13 O_13 O_13 0 1;
    O_13 a_alphav a_alphan O_13 (parameter.g/parameter.l) 0];
    B = [O_34;
         B_v;
         O_34;
         B_eta;
         O_24];
    
    Xdot = A*X + B*U;
end
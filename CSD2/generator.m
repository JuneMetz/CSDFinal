% The primary use of this function is to calculate some useful matricies,
% and to bake parameters into functions.
function [nonlin,A,B,C,D,Hess,ST,invST,clip,control_variance] = generator(parameter)
    syms x y z
    xi = [x; y; z];
    syms x_dot y_dot z_dot
    xidot=[x_dot; y_dot; z_dot];
    syms phi theta % psi already is defined
    eta = [phi; theta; sym("psi")];
    syms p q r
    nu = [p; q; r];
    % alpha already is defined
    syms alpha_dot
    
    X=[xi;xidot;eta;nu;sym("alpha");alpha_dot];

    syms u_T u_phi u_theta u_psi
    U=[u_T u_phi u_theta u_psi];
    
    [nonL, XA, XF] = nonlinear(X,U,parameter);
    nonlin=matlabFunction(simplify(nonL),"Vars", X, U);
    A = double(subs(jacobian(XA,X), X, zeros(14,1)));
    B = double(subs(XF,X,zeros(14,1)));
    C = diag(parameter.observable);
    D = zeros(14,4);
    Hess = zeros(18,18,14);
    for i = 1:14
        Hess(:,:,i) = double(subs(hessian(XA(i), [X; U]), [X; U], zeros(18,1)));
    end
    
    k = parameter.k;
    L = parameter.L;
    b = parameter.b;
    
    ST = [1 1 1 1; 0 L 0 -L; -L 0 L 0; b/k -b/k b/k -b/k];
    invST = 1/(4*b*L)*[L*b 0 -2*b L*k; L*b 2*b 0 -L*k; L*b 0 2*b L*k; L*b -2*b 0 -L*k];

    control_variance = parameter.k*parameter.omega_squared_max*parameter.K_state_control_ratio*vecnorm(ST', 1);

    syms f1 f2 f3 f4
    clipping = @(f,k,g,o2m,m,mp) piecewise(x < -k*o2m-g*(m+mp)/4, -k*o2m-g*(m+mp)/4, x > k*o2m-g*(m+mp)/4, k*o2m-g*(m+mp)/4, x);
    % unlike other groups, we clip in based on force instead of rpm.
    % Clipping bounds are mildly changed by the fact that we linearize
    % around the motors already hovering.
    sclip = simplify(clipping([f1;f2;f3;f4],parameter.k,parameter.g,parameter.o2m,parameter.m,parameter.m_p));
    clip = matlabFunction(sclip, "Vars", [f1;f2;f3;f4]);
end
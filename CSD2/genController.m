function [K, S, P] = genController(A,B,ctr_var,parameter)
    R=diag(ctr_var);
    Q = diag(1 ./ (parameter.control_weight.^2));
    [K, S, P] = lqr(A,B,Q,R);
end
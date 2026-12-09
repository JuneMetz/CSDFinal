function [K, S, P] = create_lqr_controller(A, B, Q, R)
    [controller_gain, solution, poles] = lqr(A,B,Q,R);
    K = controller_gain;
    S = solution;
    P = poles;
end
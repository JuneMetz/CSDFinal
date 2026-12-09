% given a vector of 1s and 0s that would be the diagonal of a matrix 
% (call it C), generate a P and Pinvs such that P*C*P = [eye() zero();
%                                                      zero(); zero()];
function [P, permutation] = partitioner(x)
    observable = find(x==1);
    unobservable = find(x == 0);
    permutation = [observable, unobservable];
    P = eye(length(x));
    P = P(permutation, :);
end
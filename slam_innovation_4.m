function [ state_est, cov_est] = slam_innovation(state, cov, observations, noise_observation)
% SLAM_INNOVATION The innovation of the EKF-SLAM
% Input
%  state: The current (predicted) state
%  cov: The current (predicted) covariance matrix
%  observations: The list of observations as [ID_1, x_1, y_1; ... ID_N,
%                x_N, y_N].
%  noise_observation: The variance of the measurement (a scalar).
%
% Output
%  state_est: The estimated state
%  cov_est: The estimated covariance

if isempty(observations)
    state_est = state;
    cov_est = cov;
    return
end

% number of landmarks considered so far in state and cov
num_landmarks = (length(state)-3)/2;

%%% Initialization code
H = zeros(2*length(observations), length(state));
observation_vec = zeros(length(observations)*2,1);
obs_model = zeros(length(observations)*2,1);

cosphi = cos(state(3));
sinphi = sin(state(3));

for i=1:length(observations)
    id = observations(i).id;
    if (id > num_landmarks)
        %%% Implement your code here (1. Dynamic extension of state, covariance matrix, oberservation matrix H)     
        
    end
        
    %%% Implement your code here (2. Jacobian of observation matrix H)    
    
end

%%% Implement your code here (3. Innovation of EKF)

end


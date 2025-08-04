% function to read initial state from file
function [theta_l]=readfinal_state(end_state_file)

theta_l=dlmread(end_state_file,' ');

end


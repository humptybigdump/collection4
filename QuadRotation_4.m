function sV = QuadRotation(rV,q)
% Returns a matrix sV (nx3) of n row vectors sV_i (1x3), that are rotated
% by the quaternion q (1x4) from the original vectors, stored row wiese in am matrix rV (nx3)

% Usage for different transformation types:

% Active vector rotation:
% Inertial frame -> Body frame :       q
% Body frame     -> Inertial frame:    q^(-1)

% Passive coordinate rotation:
% Inertial frame -> Body frame :       q^(-1)
% Body frame     -> Inertial frame:    q

% Formula: s = q*r*q^(-1)  (quaternions, *=quaternion multiplication)
% Evaluation in two steps: 1.: t = r*q^(-1), 2.: s = q*t
% using decomposition in scalar and vector part (s0,sV):
% z = x*y -> z0 = x0*y0-xV.*yV, zV = x0*yV + y0*xV + xV x yV

% Ensuring, that rotation quaternion q is normalized
q = q/norm(q);

% First step: t = r*q^(-1)
% scalar part: t0 = r0*q10-rV.*q1V, r0=0, q1V=-qV -> t0 = rV.*qV
% vector part: tV = r0*q1V + q10*rV + rVxq1V, r0=0, q10 = q0,
% rVxq1V=-q1VxrV=qVxrV=Q*rV (consider transposition to match dimensions)
%  -> tV = q0*rV+Q*r

t0 = rV*q(2:4).';

Q  = [ 0    -q(4)  q(3);
       q(4)  0    -q(2);
      -q(3)  q(2)  0   ];

tV = q(1).*rV+(Q*rV.').';

% Second step: s = q*t
% scalar part: is not needed
% vector part: sV = q0*tV+t0*qV+qVxtV -> sV = q0*tV+t0*qV+Q*tV
sV  = q(1).*tV+t0.*q(2:4)+(Q*tV.').';
end
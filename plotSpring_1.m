function forceobj = plotSpring(forceobj,modelobj)
    r1 = modelobj.markerobj(forceobj.im1).r0;
    r2 = modelobj.markerobj(forceobj.im2).r0;
    clr = forceobj.color;
    % Set up the spring
    p=0.2;% Pitch distance
    a=0.03;% Radius of the helis wire
    b=0.2; %Radius of the helix
    n = 5; %is the number of turns.
     
    del = atan(p/(2*pi*b));
    u=linspace(0, 2*pi, 10); % correct range, practical number of points
    v=linspace(0, 2*pi*n, 75); % practical number of points
    [u,v]=meshgrid(u,v);

    x1 = b + a*cos(u); % u, not delta
    x2 = -a*sin(u)*sin(del);
    x = (x1.*sin(v))+(x2.*cos(v)); % elementwise mult
    y = (-x1.*cos(v))+(x2.*sin(v)); % elementwise mult
    z = ((p*v)/(2*pi))+(a*sin(u)*cos(del));
    
    % Plot the spring in its initial configuration
    forceobj.patch = patch(surf2patch(surf(x, y, z,'FaceColor','none','EdgeColor','none')));
    forceobj.patch.FaceColor = clr;
    forceobj.patch.EdgeAlpha = 0;

    % Calculate stretch and rotation of the spring
    dr = (r2-r1)/norm(r2-r1);
    str = norm(r2-r1);
    d0 = [0;0;1];
  
    nr = -cross(dr, d0);
    q      = [1 0 0 0];
    q(2:4) = nr.';
    q(1)   = sqrt(norm(dr).^2 * norm(d0).^2) + dot(dr, d0);
    if norm(q) > 0
     q      = q/norm(q);
    else
     q = [0 0 1 0];
    end
    

    forceobj.initialVertices = forceobj.patch.Vertices;  % Initial config - will be written to a property later
    forceobj.str0            = str;                      % Initial stretch
    forceobj.patch.Vertices  = str*forceobj.patch.Vertices; % Stretch
    forceobj.patch.Vertices  = QuadRotation(forceobj.patch.Vertices,q); % Rotation
    forceobj.patch.Vertices  = forceobj.patch.Vertices+r1.';    % Translation
    
    


end


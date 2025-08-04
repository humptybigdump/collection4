function    [Ex,Ez,Exdx,Ezdz,Q1x,Q2x,Q1z,Q2z] = PML(h,v,dt,Lpml,f0)
[nz,nx] = size(v);
[~,~,dz,dx,~] = fdopt(v,h);

Lx = ([Lpml:-1:1,zeros(1,nx-2*Lpml),1:Lpml] )*h;
Lz = ([Lpml:-1:1,zeros(1,nz-2*Lpml),1:Lpml]')*h; 
% Lz = ([zeros(1,nz-Lpml),1:Lpml]')*h;

R0 = 1e-5;
d  = Lpml*h;

i = 1 : nz;
j = 1 : nx;
K = 3*v(i,j)*log(1/R0)/(2*d^3);

Ex  = K.*repmat(Lx.^2,nz,1);
Ez  = K.*repmat(Lz.^2,1,nx);

ax  = 2*pi*f0*(1-repmat(Lx,nz,1)./d);
az  = 2*pi*f0*(1-repmat(Lz,1,nx)./d);

axEx = ax + Ex;
azEz = az + Ez;

Exdx = dx*Ex(:);
Ezdz = dz*Ez(:);

temp    = (1+(axEx)*dt/2);
Q1x = (1-(axEx)*dt/2)./temp;
Q2x =              dt./temp;

temp    = (1+(azEz)*dt/2);
Q1z = (1-(azEz)*dt/2)./temp;
Q2z =              dt./temp;

Q1x = Q1x(:);
Q2x = Q2x(:);
Q1z = Q1z(:);
Q2z = Q2z(:);

Ez = Ez(:);
Ex = Ex(:);

end
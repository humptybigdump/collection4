%**************************************************************
%  Simulation of a 2d Random Walk Prozesses
%  With uniform or variable, symmetric flow field in y-direction
% and pipe in x direction 
%**************************************************************

clear all;
fig=figure
% create necessary arrays
range_x =10000;                           %expected x-Range for binning and plotting
range_y = 2;                            %expected y-Range for binning and plotting
discr_x = 10;                            %discretization in x-direction
discr_y = .1;                           %discretization in y-direction
X = [0:discr_x:2*range_x];         %Array for binning data along the x-axis (row vector)
Y = [range_y:-discr_y:-range_y]';       %Array for binning data along the y-axis (col vector)
numparticles = 50000;                    %number of particles
partpos_x = zeros(numparticles,1);      %contains the x-positions of the particles
partpos_y = [range_y/2:-range_y/numparticles:-range_y/2+range_y/numparticles]';%contains the y-positions of the particles
numinbin_x = zeros(length(X),1)';        %contains number of particles, accumulated over y, binned in x

% settings
dt = 40000;                               %time step in seconds Default: 600 or 100??
tmax=200*dt;                            %set maximum time as multiple of the time step
uniformflowfield = false;               %'true': flow field uniform across y. 'false': parabolic flow field
meanvel_x = 2.e-4;                      %mean flow velocity in x-direction
vel_y = 0.;                              %mean flow velocity in y-direction
D=1.e-6;                                % diffusion coefficient m^2 /s Default: 1.e-6
t_m=(0.5*range_y)^2/D                    % Time scale for lateral mixing
% calculate the flow field in x-direction (in bins to save memory)
if uniformflowfield == true
    vel_x = meanvel_x * ones(length(Y),1);
else
    vel_x = meanvel_x * (max(Y)^2 * ones(length(Y),1) - Y .* Y);
         ip=find (Y >= 0.75*max(Y) & Y <= 0.8 *max(Y));
         vel_x(ip)=100*meanvel_x*ones(length(ip),1);  
%     %   ip=find (Y >= 0.35*max(Y) & Y <= 0.4 *max(Y));
    %   vel_x(ip)=10*meanvel_x*ones(length(ip),1);  

end

uxr=sqrt(6*D*dt);                       %ingredient for random walk calculation in x-direction
uyr=sqrt(6*D*dt);                       %ingredient for random walk calculation in y-direction

%time loop
n=1;                                    %set counter for movieframe
time=0;
%aviobj = avifile('random_walk.avi');
%set starttime
while (time < tmax)                     %loop over all timesteps
    time=time+dt;                       %increase timestep
    
    %calculate random walks in x- and y-direction
    randwalk_x = uxr * 2 * (rand(numparticles,1)-0.5*ones(numparticles,1) );
    randwalk_y = uyr * 2 * (rand(numparticles,1)-0.5*ones(numparticles,1) );

    %calculate new x-position of each particle
    %new position = old position + random walk + velocity * dt
    %velocity is assigned to each particle by binned velocities
    for i = 1:length(Y)-1;              %loop over all binned velocities
        inbin = find(partpos_y < Y(i) & partpos_y >= Y(i+1));   %find all particles who are placed in the current bin
        if length(inbin) > 0            %all particles in the bin are assigned the x-velocity in the bin
            partpos_x(inbin) = partpos_x(inbin) + randwalk_x(inbin) + vel_x(i) * dt;
        end
    end
    
    %calculate new y-position of each particle
    %new position = old position + random walk + velocity * dt
    partpos_y = partpos_y + randwalk_y + vel_y * dt;
    ipout=find(partpos_y > max(Y(:,1)));
    partpos_y(ipout)=max(Y(:,1))*ones(length(ipout),1);
    ipout2=find(partpos_y < min(Y(:,1)));
    partpos_y(ipout2)=min(Y(:,1))*ones(length(ipout2),1);
    
        

    Mbla(n)=getframe;                  %Frame to capture a movie (sequence of plots) --> if not, plots are not visualized during runtime
    n=n+1;                             %increase counter for movieframe
  
    %plot the 2-d distribution
    subplot(2,1,1);                             %subdivides figure space in several plots: two rows, 1 col. Select the first plot (row by row)
    plot(partpos_x,partpos_y,'r+')
    hold on;
    plot(partpos_x(1),partpos_y(1),'go','markersize',10,'linewidth',2);
    plot(partpos_x(10),partpos_y(10),'bo','markersize',10,'linewidth',2);
    hold off;
    %plot yn vs. xn in red plus signs
    axis([-0.01*range_x range_x -range_y range_y]);
    
    tibla=['timestep ',num2str(dt), '[s], time ' num2str(time) ...
        '[s], t_m ' num2str(t_m) '[s], tau ' num2str(time/t_m)]; 
    title(tibla,'fontsize',14); 
    xlabel( 'x [m]','fontsize',14);
    ylabel( 'x [m]','fontsize',14);
    set(gca,'fontsize',14,'linewidth',2);       %sets values on all axes (gca returns a vector of all axes handles

    %Accumulate all particles in bins along the x-axis
    for i = 1 : length(numinbin_x)-1            %Loop over all bins x-direction
        inbin = find(partpos_x > X(i) & partpos_x <= X(i+1));% find indices of all particles located in one bin
        numinbin_x(i)=length(inbin);              %length of index vector == number of particles
    end
%     subplot(3,1,2);                             %subdivides figure space in several plots: two rows, 1 col. Select the first plot (row by row)
%     plot(vel_x,Y,'b--','linewidth',2);
%     tibla=['D_m_o_l ' num2str(D), ...
%         ' [m^2/s], mean(v_x) ' num2str(meanvel_x),' [m/s], var(v_x) ' num2str((std(vel_x))^2),' [m^2/s^2]' ]; 
%     title(tibla,'fontsize',14); 
%     xlabel( 'V_x [m/s]','fontsize',14);
%     ylabel( 'Y [m]','fontsize',14);
%     set(gca,'fontsize',14,'linewidth',2); 
%     %plot the 1-d distribution along the x-axis (accumulated over y)
    subplot(2,1,2);
    h1=plot(X,numinbin_x/numparticles,'b-','linewidth',2); %plot particle density vs. binned x-location
    xlabel( 'x [m]','fontsize',14);
    ylabel( 'C [N/m^3]','fontsize',14);
    set(gca,'fontsize',14,'linewidth',2); 
    ave_disloc=mean(partpos_x);
    var_disloc=var(partpos_x);
    skew_disloc=skewness(partpos_x);
    advec_ratio=ave_disloc/(mean(vel_x)*time);  
%     stat_bla=['Mean particle position <X> = ' num2str(ave_disloc)... 
%         ' [m], <X>/(<V_x>*time )= ' num2str(advec_ratio) ...
%         ', Dispersion == Variance(x)/2t = ' num2str(var_disloc/(2*time))...
%         ' [m^2/s]'];
    stat_bla=['Mean particle position <X> = ' num2str(ave_disloc)... 
        ' [m],  ' ...
        ', Dispersion == Variance(x)/2t = ' num2str(var_disloc/(2*time))...
        ' [m^2/s]'];
  %  ' [m^2/s], Skewness (x) =' num2str(skew_disloc)];

    Disp=var_disloc/(2*time);% macrodispersion
     %Disp=D;%var_disloc/(2*time);% macrodispersion
     CD=1/(sqrt(4*pi*Disp*time))*exp(-((X-mean(vel_x)*ones(1,length(X))*time).*(X-mean(vel_x)*ones(1,length(X))*time))/(4*Disp*time));
    hold on;
    bla=1/sum(CD);
    h2=plot(X,bla*CD,'r-','linewidth',2);
    legend([h1 h2],'particle distribution','N [mean(v),Dispersion]' );
    hold off;
    
    title(stat_bla,'fontsize',14); 
    xlim([-0.01*range_x range_x ]);
    F = getframe(fig);
%     aviobj = addframe(aviobj,F);
end
% close(fig)
% aviobj = close(aviobj);


 

clear
close all
clc

% Normiere: y=y/a
Ez = @(m,y) sin(m*pi*y);
Ez1 = @(y) Ez(1,y);
Ez2 = @(y) Ez(2,y);

% Entsprechend
y = 0:1e-2:1;

figure;
hold on;
plot(Ez1(y),y,'LineWidth',1.5,'DisplayName',"m=1");
plot(Ez2(y),y,'LineWidth',1.5,'DisplayName',"m=2");
xlabel("E_z/E_0");
ylabel("y/a");
xticks(-1:1);
yticks(-1:1/3:1);
grid
set(gca, 'XAxisLocation', 'origin', 'YAxisLocation', 'origin')
legend

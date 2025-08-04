%%%%%%%%%%%%%%%%%%%%%%%%%
% Numerische Mathematik %
% WS 20/21              %
% Matlab-Blatt 4        %
% Lea Hansen            %
% Alexandra Schiefer    %
%%%%%%%%%%%%%%%%%%%%%%%%%




clc
clear all
close all

%% load image 
colour = imread('rose.jpg');
 image = rgb2gray(colour);
 figure
 imshow(image)
 title('Image');

%% create Difference of Gaussian  
sigma = 0.3;
kernelSize = 3;

gauss_1 = fspecial('gaussian', kernelSize, 3*sigma);
gauss_2 = fspecial('gaussian', kernelSize, 4*sigma);

DoG = mat2gray(imfilter(image, (gauss_1 - gauss_2), 'replicate', 'same'));

figure
imshow(DoG);
title('Difference of Gaussian');

%% find keypoints

% find candidates
z = 1;
a = 1;
neighbours = zeros(8,1);

for i=2:1:size(DoG,1)-1
    for j=2:1:size(DoG,2)-1
        neighbours(1,:) = DoG(i-1, j-1);
        neighbours(2,:) = DoG(i-1, j);
        neighbours(3,:) = DoG(i-1, j+1);
        neighbours(4,:) = DoG(i, j-1);
        neighbours(5,:) = DoG(i, j+1);
        neighbours(6,:) = DoG(i+1, j-1);
        neighbours(7,:) = DoG(i+1, j);
        neighbours(8,:) = DoG(i+1, j+1);

        if DoG(i,j) > max(neighbours(:))
            candidates_max(z,1) = i;
            candidates_max(z,2) = j;
            candidates_max(z,3) = DoG(i,j);
            z = z+1;   
        end
        if DoG(i,j) < min(neighbours(:))
            candidates_min(a,1) = i;
            candidates_min(a,2) = j;
            candidates_min(a,3) = DoG(i,j);
            a = a+1;
        end
    end
end

figure
imshow(image);
hold on;
plot(candidates_max(:,2),candidates_max(:,1), 'r+', 'MarkerSize', 3, 'LineWidth', 1);
plot(candidates_min(:,2),candidates_min(:,1), 'g+', 'MarkerSize', 3, 'LineWidth', 1);   
% since there is only one candidate for a local minimum in the entire
% image from this point forward only local maxima will be considered
title('Possible Candidates for Local Extrema - red: local maxima - green: local minima');

%%
l = 1;
r = 10;
for k = 2:1: length(candidates_max)-1
     syms x_syms y_syms;
% Interpolate Taylor Polynomial      
   taylor_pol{k,1} = DoG(candidates_max(k,1),candidates_max(k,2)) + ((DoG(candidates_max(k+1,1), candidates_max(k,2)) - DoG(candidates_max(k,1),candidates_max(k,2)))*x_syms) + ((DoG(candidates_max(k,1), candidates_max(k+1,2)) - DoG(candidates_max(k,1),candidates_max(k,2)))*y_syms)...
        + 1/2*(DoG(candidates_max(k+1,1), candidates_max(k,2)) - 2*DoG(candidates_max(k,1),candidates_max(k,2)) + DoG(candidates_max(k-1,1), candidates_max(k,2)))*x_syms^2 ...
        + 1/2*(DoG(candidates_max(k,1), candidates_max(k+1,2)) - 2*DoG(candidates_max(k,1),candidates_max(k,2)) + DoG(candidates_max(k,1), candidates_max(k-1,2)))*y_syms^2 ...
        + (DoG(candidates_max(k+1,1), candidates_max(k+1,2)) - DoG(candidates_max(k+1,1), candidates_max(k,2)) - DoG(candidates_max(k,1), candidates_max(k+1,2)) + 2*DoG(candidates_max(k,1),candidates_max(k,2)) - DoG(candidates_max(k-1,1),candidates_max(k,2)) - DoG(candidates_max(k,1),candidates_max(k-1,2)) + DoG(candidates_max(k-1,1),candidates_max(k-1,2)))*x_syms*y_syms;

% more accurate location
x_dach(k,1) = (DoG(candidates_max(k+1,1), candidates_max(k,2)) - DoG(candidates_max(k,1), candidates_max(k,2))) / (DoG(candidates_max(k+1,1), candidates_max(k,2)) - 2*DoG(candidates_max(k,1), candidates_max(k,2)) + DoG(candidates_max(k-1,1), candidates_max(k,2)));
x_dach(k,2) = (DoG(candidates_max(k,1), candidates_max(k+1,2)) - DoG(candidates_max(k,1), candidates_max(k,2))) / (DoG(candidates_max(k,1), candidates_max(k+1,2)) - 2*DoG(candidates_max(k,1), candidates_max(k,2)) + DoG(candidates_max(k,1), candidates_max(k-1,2)));

% Eliminate Edge Response
Hesse(1,1) =  (DoG(candidates_max(k+1,1), candidates_max(k,2)) - 2*DoG(candidates_max(k,1), candidates_max(k,2)) + DoG(candidates_max(k-1,1), candidates_max(k,2)));
Hesse(1,2) =  (DoG(candidates_max(k+1,1), candidates_max(k+1,2)) - DoG(candidates_max(k+1,1), candidates_max(k,2)) - DoG(candidates_max(k,1), candidates_max(k+1,2)) + 2*DoG(candidates_max(k,1), candidates_max(k,2)) - DoG(candidates_max(k-1,1), candidates_max(k,2)) - DoG(candidates_max(k,1), candidates_max(k-1,2)) + DoG(candidates_max(k-1,1), candidates_max(k-1,2)));
Hesse(2,1) =  Hesse(1,2);
Hesse(2,2) =  (DoG(candidates_max(k,1), candidates_max(k+1,2)) - 2*DoG(candidates_max(k,1), candidates_max(k,2)) + DoG(candidates_max(k,1), candidates_max(k-1,2)));

if abs(subs(taylor_pol{k,1}, [x_syms,y_syms], [x_dach(k,1),x_dach(k,2)]))> 0.03 && trace(Hesse)^2 / det(Hesse) >= (r+1)^2/r
    location(l,1) = candidates_max(k,1) + x_dach(k,1);
    location(l,2) = candidates_max(k,2) + x_dach(k,2);
    l = l+1;
end
end

figure
imshow(image);
hold on;
plot(location(:,2),location(:,1), 'r+', 'MarkerSize', 4, 'LineWidth', 1);
title('Accurate Positions of Local Extrema After Elimination of Edge Response');



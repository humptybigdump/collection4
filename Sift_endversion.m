%Numrical Mathematic
%Matlab-4
%Lili Gao;
%QilinZhang;
%Bo Wang;
%Lowe decomposes the SIFT algorithm into the following four steps:
%1. Identify potential points of interest that are invariant to scale and rotation through Gaussian differential function.
%2. Key point positioning: At the location of each target, a fine-fitting model is used to determine the location and scale.
%3. Direction determination: Based on the partial gradient direction of the image, one or more directions are assigned to each key point position. 
%   All subsequent operations on the image data are transformed relative to the direction, size and position of the key points, thereby providing invariance to these transformations.
%4. Key point description: In the neighborhood around each key point, measure the local gradient of the image on an extended scale. 
%   These gradients are transformed into a representation that allows relatively large local shape deformations and illumination changes.
%for this exercise realize step 1,2.
%thanks for David G. Lowe 
%thanks the idea from https://blog.csdn.net/sununs11/article/details/51476130
%% initial image
clear all;
 close all;
img = imread('lena.jpg');
[~,~,ColorChannel] = size(img);
if ColorChannel > 1
    img = rgb2gray(img);
end
img=im2double(img);
origin=img;
ScaleSpaceNum = 3; % number of scale space intervals
SigmaOrigin = 2^0.5; % default sigma
ScaleFactor = 2^(1/ScaleSpaceNum);
StackNum = ScaleSpaceNum + 3; % number of stacks = number of scale space intervals + 3
OctaveNum = 3;
GaussianFilterSize = fix(6*ScaleFactor+1);%Gaussian template matrix size 6 sigma
OctaveImage = {OctaveNum,StackNum}; % save the Gaussian-filtered results of image
OctaveImageDiff = {OctaveNum,StackNum-1}; % save the Difference of Gaussian-filtered results of image

%% Gaussian Convolution of Images in Each Octave
ImgOctave = cell(OctaveNum,1);
for Octave = 1:OctaveNum
    Sigma = SigmaOrigin * 2^(Octave-1); % when up to a new octave, double the sigma
    ImgOctave{Octave} = imresize(img, 2^(-(Octave-1)));%Downsampling
    for s = 1:StackNum
        SigmaScale = Sigma * ScaleFactor^(s-2);
        % calculate Guassian kernel
        GaussianFilter = fspecial('gaussian',[GaussianFilterSize,GaussianFilterSize],SigmaScale);
        % do convolution with Gassian kernel
        OctaveImage{Octave,s} = imfilter(ImgOctave{Octave}, GaussianFilter,'symmetric');
    end  
end
% calculate difference of Gaussian 
for Octave = 1:OctaveNum
    for s = 1:StackNum-1
        OctaveImageDiff{Octave,s} = OctaveImage{Octave,s+1} - OctaveImage{Octave,s};
    end
end
%% Find the local minima and maxima between stacks
DiffMinMaxMap = cell(OctaveNum,StackNum-3);
for Octave = 1:OctaveNum           %octave 1:3;s 2:4
    for s = 2:size(OctaveImageDiff,2)-1
        CompareDiffImg = zeros(size(OctaveImage{Octave,1},1)-2,size(OctaveImage{Octave,1},2)-2,27);%finde max min in 27 pixel
        indx = 0; % 3rd dimension indx for CompareDiffImg
        for s2 = s-1:s+1
            for k = 1:9
                [i,j] = ind2sub([3,3],k);
                CompareDiffImg(:,:,indx+k) = OctaveImageDiff{Octave,s2}(i:end-3+i,j:end-3+j);
            end
            indx = indx + 9;
        end
        [~,MinMap] = min(CompareDiffImg,[],3);
        MinMap = (MinMap == 14);
        [~,MaxMap] = max(CompareDiffImg,[],3);
        MaxMap = (MaxMap == 14);
        DiffMinMaxMap{Octave,s-1} = MinMap + MaxMap; % the center indx is 9 + 5 = 14
    end
end
%% Accurate keypoint localization
UnstableExtremaThreshold = 0.03; % set the threshold as 0.03 (the same as the original paper)
DiffMinMaxMapAccurate = DiffMinMaxMap;
for Octave = 1:OctaveNum
    Sigma = SigmaOrigin * 2^(Octave-1);
    for DiffMinMaxMapIndx = 1:size(DiffMinMaxMap,2)
        Map = DiffMinMaxMap{Octave,DiffMinMaxMapIndx};
        SSCindx = find(Map); % Scale-Space-Corner Index
        if isempty(SSCindx)
            continue;
        end
        for ssc = 1:length(SSCindx)
            [Row,Col] = ind2sub([size(Map,1),size(Map,2)], SSCindx(ssc));
            if (Row <= 1) || (Row >= size(Map,1)) || (Col <= 1) || (Col >= size(Map,2))
                DiffMinMaxMapAccurate{Octave,DiffMinMaxMapIndx}(Row,Col) = 0; % discard out of matrix boundary
                continue;
            end
            RowDiff = OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row+1,Col) - OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row-1,Col);
            ColDiff = OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row,Col+1) - OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row,Col-1);
            ScaleDiff = OctaveImageDiff{Octave,DiffMinMaxMapIndx+2}(Row,Col) - OctaveImageDiff{Octave,DiffMinMaxMapIndx}(Row,Col);
            offset = [2; 2; Sigma * ScaleFactor^(DiffMinMaxMapIndx) - Sigma * ScaleFactor^(DiffMinMaxMapIndx-2)];
            DxHat = OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row,Col) + 0.5 * ([RowDiff,ColDiff,ScaleDiff] * offset);
            if abs(DxHat) < UnstableExtremaThreshold
                DiffMinMaxMapAccurate{Octave,DiffMinMaxMapIndx}(Row,Col) = 0; % discard unstable extrema
            end
        end
    end
end
%% Eliminating edge responses
gamma = 10; % set the threshold gamma as 10 (the same as the original paper)
DetermineThreshold = (gamma + 1)^2 / gamma;
DiffMinMaxMapNoEdge = DiffMinMaxMapAccurate;
for Octave = 1:OctaveNum
    for DiffMinMaxMapIndx = 1:size(DiffMinMaxMap,2) 
        Map = DiffMinMaxMapAccurate{Octave,DiffMinMaxMapIndx};
        SSCindx = find(Map); % Scale-Space-Corner Index
        if isempty(SSCindx)
            continue;
        end
        for ssc = 1:length(SSCindx)
            [Row,Col] = ind2sub([size(Map,1),size(Map,2)], SSCindx(ssc));
            if (Row <= 1) || (Row >= size(Map,1)) || (Col <= 1) || (Col >= size(Map,2))
                DiffMinMaxMapNoEdge{Octave,DiffMinMaxMapIndx}(Row,Col) = 0; % discard out of matrix boundary
                continue;
            end
            Dyy = OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row+1,Col) - 2*OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row,Col) + OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row-1,Col);
            Dxx = OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row,Col+1) - 2*OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row,Col) + OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row,Col-1);
            Dxy = OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row-1,Col+1) - OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row-1,Col-1) - OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row+1,Col+1) + OctaveImageDiff{Octave,DiffMinMaxMapIndx+1}(Row+1,Col-1);
            TrH = Dxx + Dyy;
            DetH = Dxx*Dyy - Dxy^2;
            if ((TrH^2 / DetH) >= DetermineThreshold)
                DiffMinMaxMapNoEdge{Octave,DiffMinMaxMapIndx}(Row,Col) = 0; % discard unstable extrema
            end
        end
    end
end
%% image show
close all;
imgtemp = img*0.5;
imgtemp(2:end-1,2:end-1) = (imgtemp(2:end-1,2:end-1) + (DiffMinMaxMap{1,1}+DiffMinMaxMap{1,2}+DiffMinMaxMap{1,3}))*255;
figure,imshow(uint8(imgtemp));
imgtemp2 = img*0.5;
imgtemp2(2:end-1,2:end-1) = (imgtemp2(2:end-1,2:end-1) + (DiffMinMaxMapAccurate{1,1}+DiffMinMaxMapAccurate{1,2}+DiffMinMaxMapAccurate{1,3}))*255;
figure,imshow(uint8(imgtemp2));
imgtemp3 = img*0.5;
imgtemp3(2:end-1,2:end-1) = (imgtemp3(2:end-1,2:end-1) + (DiffMinMaxMapNoEdge{1,1}+DiffMinMaxMapNoEdge{1,2}+DiffMinMaxMapNoEdge{1,3}))*255;
figure,imshow(uint8(imgtemp3));
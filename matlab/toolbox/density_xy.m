function [XI,YI,DENS] = density_xy(X,Y,Ix,Iy)

%=======================================================================
% Caculate the points density in x-y diagram
%
% Usage
%   [XI,YI,DENS] = density_xy(X,Y,Ix,Iy)
% Input
%    X ,Y  -- input vectors
%    Ix,Iy -- linearly segregated sections in X,Y axis
% Output
%    XI,YI -- center x,y-index of each subregion 
%    DENS  -- points density in the XI-YI plane
%
% Example
%    X = rand(20000,1);           Ix= 0:0.1:1;
%    Y = (X+rand(20000,1)*0.2)*5; Iy=-2:0.1:10;
% % show point density in x-y plan
%    [XI,YI,DENS] = fun_diag11_densxy(X,Y,Ix,Iy); 
%    DENS(DENS==0)=NaN;
%    pcolor(XI,YI,DENS); colorbar; shading flat;
%                               Yun Li, 2013-Apr-16
%  Modified by Zhixuan Feng Aug 3, 2015
%=======================================================================

%#######################
%## check segregation ##
%#######################
if min(X(:))<min(Ix) || max(X(:))>max(Ix)
    disp(['WARNING: X points out of range [' num2str(min(Ix)) ' ' num2str(max(Ix)) ']'])
end
if min(Y(:))<min(Iy) || max(Y(:))>max(Iy)
    disp(['WARNING: Y points out of range [' num2str(min(Iy)) ' ' num2str(max(Iy)) ']'])
end

%###########
%## index ##
%###########
Ixstr = Ix(1); dIx = diff(Ix(1:2));
IIx = 0.5*(Ix(1:end-1)+Ix(2:end)); 
NX = length(IIx);
Iystr = Iy(1); dIy = diff(Iy(1:2));
IIy = 0.5*(Iy(1:end-1)+Iy(2:end));
NY = length(IIy);
XI = repmat(IIx(:)',[NY 1]);
YI = repmat(IIy(:) ,[1 NX]);

%################
%## projection ##
%################
Xid = ceil((X-Ixstr)/dIx);  % X-axis
Yid = ceil((Y-Iystr)/dIy);  % Y-axis
Tid = NY.*(Xid-1)+Yid; % index of if reshape the matrix to a vector
DENS = reshape(hist(Tid(:),1:NX*NY),[NY,NX]);
clear Ixstr Iystr dIx dIy IIx IIy Xid Yid Tid;



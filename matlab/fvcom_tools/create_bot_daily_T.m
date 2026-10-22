%% this script is used to create daily, depth-averaged TS so we can use it to derive zooplankton based on SOM results

clc;clear

for year=1978:2016
	for month=1:12
month
		if month < 10
		fname=['../gom3_',num2str(year),'0',num2str(month),'.nc'];
		else
                fname=['../gom3_',num2str(year),num2str(month),'.nc'];
		end

		time=ncread(fname,'time');
		ind_tmp=find(mod(time,1)==0);
		ind=ind_tmp(1:end-1);
	
		for i=1:length(ind)
		temp(i,:)=squeeze(mean(ncread(fname,'temp',[1,45,ind(i)],[Inf,1,1]),2));
		end
		eval(['temp_',num2str(year),'_',num2str(month),'_bot=temp;'])

		eval(['save temp_',num2str(year),'_',num2str(month),'_bot temp_',num2str(year),'_',num2str(month),'_bot'])

		clear temp*

	
	end
! mv *.mat ./mat_file
end



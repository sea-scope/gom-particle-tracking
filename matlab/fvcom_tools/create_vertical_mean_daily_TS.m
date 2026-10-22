%% this script is used to create daily, depth-averaged TS so we can use it to derive zooplankton based on SOM results

clc;clear

for year=1978:2015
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
		temp(i,:)=squeeze(mean(ncread(fname,'temp',[1,1,ind(i)],[Inf,Inf,1]),2));
		salt(i,:)=squeeze(mean(ncread(fname,'salinity',[1,1,ind(i)],[Inf,Inf,1]),2));	
		end
		eval(['temp_',num2str(year),'_',num2str(month),'=temp;'])
                eval(['salt_',num2str(year),'_',num2str(month),'=salt;'])

		eval(['save temp_',num2str(year),'_',num2str(month),' temp_',num2str(year),'_',num2str(month)])
                eval(['save salt_',num2str(year),'_',num2str(month),' salt_',num2str(year),'_',num2str(month)])

		clear temp* salt*

	
	end
! mv *.mat ./mat_file
end



% Calculating new soil average from both depth integrated and point sensors

function CombinedSWC = CalcSWC()

% read FLUXNET data with integrated sensor data
fluxnetHR= readtable("../input_data/FLX_US-UMB_FLUXNET2015_SUBSET_HR_2000-2014_1-4.csv");
fluxnetHH=readtable("../input_data/AMF_US-UMB_FLUXNET_FULLSET_HH_2007-2021_3-5.csv");

TimeHR = datetime(num2str(fluxnetHR.TIMESTAMP_START),'InputFormat','yyyyMMddHHmm');
TimeHH = datetime(num2str(fluxnetHH.TIMESTAMP_START),'InputFormat','yyyyMMddHHmm');

SWCHR = fluxnetHR.SWC_F_MDS_1(:);
SWCHH = fluxnetHH.SWC_F_MDS_1(:);
intSWC = [SWCHR(year(TimeHR)<2007);SWCHH];
intSWC(intSWC==-9999)=nan;

% read base data product that includes point SWC measurements
ptHR = readtable("../input_data/AMF_US-UMB_BASE_HR_10-1.csv");
ptHH = readtable("../input_data/AMF_US-UMB_BASE_HH_24-5.csv");

ptTimeHR = datetime(num2str(ptHR.TIMESTAMP_START),'InputFormat','yyyyMMddHHmm');
ptTimeHH = datetime(num2str(ptHH.TIMESTAMP_START),'InputFormat','yyyyMMddHHmm');

ptHR = ptHR(ptTimeHR==TimeHR,:);
ptHH = ptHH(ptTimeHH<=TimeHH(end) & ptTimeHH>=TimeHH(1), :);

% calculated weighted average of SWC from 0 to 30 cm deep from point
% measurements

% SWC_1_2_1 = 5cm deep
% SWC_1_3_1 = 15cm deep
% SWC_1_4_1 = 30cm deep

SWC_5cm = [nan(size(ptHR.TIMESTAMP_START(year(TimeHR)<2007)));ptHH.SWC_1_2_1];
SWC_15cm = [nan(size(ptHR.TIMESTAMP_START(year(TimeHR)<2007)));ptHH.SWC_1_3_1];
SWC_30cm = [nan(size(ptHR.TIMESTAMP_START(year(TimeHR)<2007)));ptHH.SWC_1_4_1];

SWC_5cm(SWC_5cm==-9999)=nan;
SWC_15cm(SWC_15cm==-9999)=nan;
SWC_30cm(SWC_30cm==-9999)=nan;

avg  = SWC_5cm*(10/30) + SWC_15cm*(12.5/30) + SWC_30cm*(7.5/30);


CombinedSWC = mean([avg(:), intSWC(:)], 2, 'omitnan');

end
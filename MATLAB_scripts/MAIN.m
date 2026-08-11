%% This script will run all MATLAB scripts needed for the analysis.
% It will find the annual mean growth and biomass increments from the band
% dendrometer data, find the seasonal means of each environmental variable,
% detrend both growth/biomass increment and seasonal environmental
% variables, and check cross correlations among seasonal variables.
% 
% It will generate figures 2 and 3 in the "figures" folder of the main directory 
% and log results of statistical tests excluded from figures, but mentioned
% in the text in "AdditionalInfo.txt".
%
% Calculated means will be saved as csv file in the "vars" folder of the
% main directory.

clear

% open a text file to log significant results
fileID = fopen('AdditionalInfo.txt', 'w');
currentDate = datetime("now");
formattedDate = string(currentDate, 'dd-MMM-yyyy HH:mm');
fprintf(fileID, 'Start of %s Analysis \n', formattedDate);

% create directory to save annual mean trending and detrended growth and
% biomass, along with annual season trending and detrended environmental
% variables

mkdir('../vars')

% create folder for both figures included in paper and extra figures
mkdir('../figures')
mkdir('../figures/main')
mkdir('../figures/extra')

% read file with radial growth and biomass increments for all band
%dendrometer observations
bands = readtable('../input_data/UMB_UMd_upload_V3.csv'); % CHANGE NAME

% filter to only bands in the UMB plot (exclude UMd)
bands = bands(strcmp(bands.site_ID,'UMB'), :);

% make year column
bands.year = year(bands.band_reading_date);

% filter for when environmental data is available
bands = bands(bands.year>=2000&bands.year<=2021,:);

% calculate annual mean diameter growth, biomass increment, and observation count
%for each species, entire plot, and isohydric/anisohydric species groupings
[AnnualMeanGrowth, AnnualMeanBiomass, ObsCount] = calcGrowthBiomassCount(bands);

% save values in "vars" folder
writetable(AnnualMeanGrowth, "../vars/AnnualMeanGrowth.csv")
writetable(AnnualMeanBiomass, "../vars/AnnualMeanBiomass.csv")
writetable(ObsCount, "../vars/ObsCount.csv")

% detrend annual mean radial growth and biomass
[dAnnualMeanGrowth, dAnnualMeanBiomass] = detrendGrowthBiomass(fileID, AnnualMeanGrowth,AnnualMeanBiomass);

% save values in "vars" folder
writetable(dAnnualMeanGrowth, "../vars/dAnnualMeanGrowth.csv")
writetable(dAnnualMeanBiomass, "../vars/dAnnualMeanBiomass.csv")

% calculate SWC as average between integrated and point sensors
CombinedSWC = CalcSWC();

%Calculate and detrend 3-month period, growing/dormant, and annual environmental means
environmentalMean(fileID, CombinedSWC);

% calculate cross correlations between environmental variables grouped into
% three month seasons
crossCorrEnvironmental(fileID);

% create figures for paper
generateGraphs(AnnualMeanGrowth, dAnnualMeanGrowth, AnnualMeanBiomass, ObsCount, bands);

% convert biomass into per area units and save file to "vars" folder
biomassPerArea(AnnualMeanBiomass)

fclose(fileID);
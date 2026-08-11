function biomassPerArea(AnnualMeanBiomass)

% read census data
census = readtable('../input_data/US_UMB_UMd_Census_AllPlots_AllYears_v2.csv');

census.species_acronym = lower(string(census.species_acronym));
census.plot_ID = string(census.plot_ID);

%filtering to UMB only (exclude UMd)
census = census(strcmp(census.site_ID, 'UMB'),:);

% get list of unique species
spec = unique(census.species_acronym);

%% finding number of each species in all plots (also recording plots measured each year)

clear plotPerYr

censusYrs = unique(census.census_year)';
censusObs = nan(length(censusYrs),length(spec)+1);
plotPerYr = cell(length(censusYrs),2);

for i = 1:length(censusYrs)
    yr = censusYrs(i);
    yrSub = census.census_year == yr;

    censusObs(i,1) = yr;
    
    for sp = 1:length(spec)
        specSub = strcmp(census.species_acronym, spec{sp});

        censusObs(i,sp+1) = sum(yrSub & specSub & ~isnan(census.dbh_cm));
    end

    plotPerYr{i,1} = yr;
    plotPerYr{i,2} = unique(census.plot_ID(yrSub));
end


%% calculate total area for each census year based on census plot included
plotData = readtable("../input_data/US_UMB_UMd_flux_plots_locations_highPrecision_2023.csv");
plotData.Plot_ID = string(plotData.Plot_ID);
%filter to only UMB plots (avoid duplicates)
plotData = plotData(strcmp(plotData.Site_ID, 'US-UMB'),:);

%plotData.area_m2 = plotData.plot_area_hectares*10000;

areaPerYr = nan(length(censusYrs),2);
areaPerYr(:,1) = censusYrs';

for i=1:length(censusYrs)
    plotSub = ismember(plotData.Plot_ID, plotPerYr{i,2});
    areaPerYr(i,2) = sum(plotData.plot_area_hectares(plotSub));
end

%% divide count numbers by area for each year to get density per spec per year

denom = repmat(areaPerYr(:,2), 1,length(spec));
specDensity = censusObs(:,2:end)./denom;

totalDensity = sum(specDensity, 2);



specDensityTable = array2table(specDensity, 'VariableNames',spec');
specDensityTable.Year = censusYrs';
specDensityTable.AllSpec = totalDensity;
selectSpec = {'acru','acsa','bepa','fagr','pist','pogr','potr','quru'};

for i=1:length(selectSpec)
    plot(censusYrs,specDensityTable.(selectSpec{i}),'.-', 'DisplayName',selectSpec{i});
    hold on
end
legend();

title('stand density by species (# trees/ha)');

writetable(specDensityTable, 'specDensityTable.csv');
%% interpolate density

interpSpecDensity = nan(22,8);
allYrs = (2000:1:2021)';

%filter out 2003,2006 that had did not sample as many plots
censusYrsRep = [1997,2001,2010,2015,2021];
specDensityTableRep = specDensityTable(ismember(specDensityTable.Year, censusYrsRep),:);

specDensityTableRep = specDensityTableRep(:,[selectSpec,{'Year'}]);


for m=1:1:8
    interpSpecDensity(:,m) = interp1(specDensityTableRep.Year,specDensityTableRep{:,m},allYrs);
end

%% mult density by average biomass per species

biomassPerSpec = interpSpecDensity.*AnnualMeanBiomass{:,2:9};
%kg/ha                trees/ha        x kg/tree

totalBiomass = sum(biomassPerSpec,2);

biomassPerSpec = array2table(biomassPerSpec, 'VariableNames', selectSpec);
biomassPerSpec.total = totalBiomass;

biomassPerSpec.year = allYrs;

writetable(biomassPerSpec, '../vars/biomass_inc_kgc_per_ha_yr.csv')
% biomassPerSpec is in kg/ha-yr
end
% Detrend annual mean diameter growth and biomass increment for each
% species, all species, and an/isohydric species groupings

function [dAnnualMeanGrowth, dAnnualMeanBiomass] = detrendGrowthBiomass(fileID, AnnualMeanGrowth, AnnualMeanBiomass)

    n=(1:1:22)';
    dAnnualMeanGrowth = AnnualMeanGrowth;
    dAnnualMeanBiomass = AnnualMeanBiomass;

    fprintf(fileID, 'Start of Detrending \n');

    col_names = AnnualMeanGrowth.Properties.VariableNames;

    for m=2:1:length(col_names)
        name = col_names{m};

        % linear regression on each column of mean annual growth increment 
        [a,~,~,~,stats] = regress(AnnualMeanGrowth{:,name},[ones(size(n)) n]);

        if stats(3)<=0.05
            fprintf(fileID, '%s growth increment is trending (coefficient:%d, R:%d p:%d) \n', name, a(2), stats(1), stats(3));
            dAnnualMeanGrowth{:,name} = detrend(AnnualMeanGrowth{:,name});
        else
            fprintf(fileID, '%s growth increment is NOT trending (p:%d) \n', name, stats(3));
        end

        % linear regression on each column of mean annual biomass increment 
        [a,~,~,~,stats] = regress(AnnualMeanBiomass{:,name},[ones(size(n)) n]);

        if stats(3)<=0.05
            fprintf(fileID, '%s biomass increment is trending (coefficient:%d, R:%d p:%d) \n', name, a(2), stats(1), stats(3));
            dAnnualMeanBiomass{:,name} = detrend(AnnualMeanBiomass{:,name});
        else
            fprintf(fileID, '%s biomass increment is NOT trending (p:%d) \n', name, stats(3));
        end

    end

    % write spacer to file
    fprintf(fileID, '\n \n \n');

end




% This script reads in AmeriFlux Network data, drought indices, 
% pre-processed annual growth data from the band dendrometer data at UMBS. 
% It groups the AF data by three-month periods and growing/dormant seasons 
% and runs linear regressions with annual growth with up to three year lags. 
% It generates figures included in paper as well as tables with R^2 and
% p-values for all significant relationships between environmental factors
% and growth.

%Needs AF files, SPEI/SPI, and output of IncrementBandMasterAnalysis.m

%need to add new spi data, biomass versions of graphs w growth

function generateGraphs(AnnualMeanGrowth, dAnnualMeanGrowth, AnnualMeanBiomass, ObsCount,bands)

%% FIGURE #2 --------------------------------------------------------------
% Species composition of observations over time
    
rainbow = [
    227  26  28   % #E31A1C quru
    251 154 153   % #FB9A99 fagr
     31 120 180   % #1F78B4 acru
    166 206 227   % #A6CEE3 acsa
    178 223 138   % #B2DF8A bepa
     51 160  44   % #33A02C pist
    152  78 163   % #984EA3 pogr
    196 161 201   % #C4A1C9 potr
] / 255;

figure(2000);

b = bar([ObsCount.QURU, ObsCount.FAGR, ObsCount.ACRU, ...
    ObsCount.ACSA,ObsCount.BEPA, ObsCount.PIST, ...
    ObsCount.POGR, ObsCount.POTR], 'stacked');
for i = 1:8
    b(i).FaceColor = rainbow(i, :);
end

years = (2000:2021)';
xticks(1:length(years));
xticklabels(string(years));
xlabel("Year",'FontWeight','bold')
ylabel('Number of Observations','FontWeight','bold');
legend('QURU','FAGR','ACRU','ASCA','BEPA','PIST','POGR','POTR', 'Location','northwest','NumColumns', 2);

% save figure
exportgraphics(gcf, "../figures/main/fig_2.png", 'Resolution', 300)

%% Figure #3 --------------------------------------------------------------
% Climate factors over time

figure(3000)
t = tiledlayout(3,2, "TileSpacing","compact");
t.TileIndexing = 'columnmajor'; % Changes to vertical order

seasonUMBSWC = readtable('..\vars\seasonUMBSWC.csv');
seasonUMBTA = readtable('..\vars\seasonUMBTA.csv');
seasonUMBPAR = readtable('..\vars\seasonUMBPAR.csv');
seasonUMBVPD = readtable('..\vars\seasonUMBVPD.csv');
seasonUMBSPI = readtable('..\vars\seasonUMBSPI.csv');
seasonUMBSPEI = readtable('..\vars\seasonUMBSPEI.csv');

colors = [
    0.6510  0.8078  0.8902
    0.1216  0.4706  0.7059
    0.6980  0.8745  0.5412
    0.2000  0.6275  0.1725
    0.9843  0.6039  0.6000
    0.8902  0.1020  0.1098
    0.9922  0.7490  0.4353
    1.0000  0.4980  0
    0.7922  0.6980  0.8392
    0.4157  0.2392  0.6039
    1.0000  0.9294  0.4353   
    0.9216  0.7529  0.0078
];

nexttile
[a,~,~,~,stats] = regress(seasonUMBSPEI.SPEI_G,[seasonUMBSPEI.Year,ones(size(seasonUMBSPEI.Year))]);
plot(seasonUMBSPEI.Year,seasonUMBSPEI.SPEI_G, 'LineWidth', 2, 'Color', colors(1,:), 'DisplayName','Growing SPEI');
hold on;
synX = (min(seasonUMBSPEI.Year):0.1:max(seasonUMBSPEI.Year))';
plot(synX,[synX ones(size(synX))]*a,'--', 'LineWidth', 1, 'Color', colors(1,:), 'HandleVisibility','off' );

[a,~,~,~,stats] = regress(seasonUMBSPEI.SPEI_D,[seasonUMBSPEI.Year,ones(size(seasonUMBSPEI.Year))]);
plot(seasonUMBSPEI.Year,seasonUMBSPEI.SPEI_D, 'LineWidth', 2, 'Color', colors(2,:), 'DisplayName','Dormant SPEI');
plot(synX,[synX ones(size(synX))]*a,'--', 'LineWidth', 1, 'Color', colors(2,:), 'HandleVisibility','off' );

ylabel('SPEI','FontWeight','bold');
legend();
set(gca, 'XTickLabel', []);
text(0.02, 0.9, 'a','Units', 'normalized',  'FontSize', 12);
xlim([2000 2025]);

nexttile
plot(seasonUMBSPI.Year,seasonUMBSPI.SPI_G, 'LineWidth', 2, 'Color',colors(3,:), 'DisplayName','Growing SPI');
hold on;
plot(seasonUMBSPI.Year,seasonUMBSPI.SPI_D, 'LineWidth', 2, 'Color',colors(4,:), 'DisplayName','Dormant SPI');
[a,~,~,~,stats] = regress(seasonUMBSPI.SPI_D,[seasonUMBSPI.Year,ones(size(seasonUMBSPI.Year))]); %R=0.2283, p=0.0285
synX = (min(seasonUMBSPI.Year):0.1:max(seasonUMBSPI.Year))';
plot(synX,[synX ones(size(synX))]*a,'--', 'LineWidth', 1, 'Color', colors(4,:), 'HandleVisibility','off' );

ylabel('SPI','FontWeight','bold');
text(0.02, 0.9, 'b','Units', 'normalized',  'FontSize', 12);
legend();
set(gca, 'XTickLabel', []); 
[a,~,~,~,stats] = regress(seasonUMBSPI.SPI_G,[seasonUMBSPI.Year,ones(size(seasonUMBSPI.Year))]); %p=0.0779

nexttile
plot(seasonUMBSWC.Year,seasonUMBSWC.Growing, 'LineWidth', 2, 'Color', colors(5,:), 'DisplayName','Growing SWC');
hold on;
[a,~,~,~,stats] = regress(seasonUMBSWC.Growing,[seasonUMBSWC.Year,ones(size(seasonUMBSWC.Year))]); %R2=0.55, p=0.0001

synX = (min(seasonUMBSWC.Year):0.1:max(seasonUMBSWC.Year))';
plot(synX,[synX ones(size(synX))]*a,'--', 'LineWidth', 1, 'Color', colors(5,:), 'HandleVisibility','off' );

plot(seasonUMBSWC.Year,seasonUMBSWC.Dormant, 'LineWidth', 2, 'Color', colors(6,:), 'DisplayName','Dormant SWC');
[a,~,~,~,stats] = regress(seasonUMBSWC.Dormant,[seasonUMBSWC.Year,ones(size(seasonUMBSWC.Year))]); %R2=0.61, p<0.00001

plot(synX,[synX ones(size(synX))]*a,'--', 'LineWidth', 1, 'Color', colors(6,:), 'HandleVisibility','off' );
legend();
ylabel('SWC (%)','FontWeight','bold');
text(0.02, 0.9, 'c','Units', 'normalized',  'FontSize', 12);
xlim([2000 2025]);
xlabel('Year','FontWeight','bold');


nexttile
plot(seasonUMBTA.Year,seasonUMBTA.Growing, 'LineWidth', 2, 'Color', colors(7,:), 'DisplayName','Growing TA');
hold on;

plot(seasonUMBTA.Year,seasonUMBTA.Dormant, 'LineWidth', 2, 'Color', colors(8,:), 'DisplayName','Dormant TA');
legend();
ylabel('TA (\circC)','FontWeight','bold');
set(gca, 'XTickLabel', []);
text(0.02, 0.9, 'd','Units', 'normalized',  'FontSize', 12);
xlim([2000 2025]);

nexttile
plot(seasonUMBVPD.Year,seasonUMBVPD.Growing, 'LineWidth', 2, 'Color', colors(9,:), 'DisplayName','Growing VPD');
hold on;
plot(seasonUMBVPD.Year,seasonUMBVPD.Dormant, 'LineWidth', 2, 'Color', colors(10,:), 'DisplayName','Dormant VPD');
legend();
set(gca, 'XTickLabel', []);

ylabel('VPD (hPa)','FontWeight','bold');
text(0.02, 0.9, 'e','Units', 'normalized',  'FontSize', 12);
xlim([2000 2025]);


% Neither growing/dormant VPD is changing
[a,~,~,~,stats] = regress(seasonUMBVPD.Growing,[seasonUMBVPD.Year,ones(size(seasonUMBVPD.Year))]) % p=0.2065
[a,~,~,~,stats] = regress(seasonUMBVPD.Dormant,[seasonUMBVPD.Year,ones(size(seasonUMBVPD.Year))]) %p=0.877


% Neither growing/dormant TA is changing signficantly
[a,~,~,~,stats] = regress(seasonUMBTA.Growing,[seasonUMBTA.Year,ones(size(seasonUMBTA.Year))]) %p=0.4471
[a,~,~,~,stats] = regress(seasonUMBTA.Dormant,[seasonUMBTA.Year,ones(size(seasonUMBTA.Year))]) %p=0.4427

nexttile
plot(seasonUMBPAR.Year,seasonUMBPAR.Growing, 'LineWidth', 2, 'Color', colors(11,:), 'DisplayName','Growing PAR');
hold on;
[a,~,~,~,stats] = regress(seasonUMBPAR.Growing,[seasonUMBPAR.Year,ones(size(seasonUMBPAR.Year))]) %R2=0.38,p=0.0021

synX = (min(seasonUMBPAR.Year):0.1:max(seasonUMBPAR.Year))';
plot(synX,[synX ones(size(synX))]*a,'--', 'LineWidth', 1, 'Color', colors(11,:), 'HandleVisibility','off' );

plot(seasonUMBPAR.Year,seasonUMBPAR.Dormant, 'LineWidth', 2, 'Color', colors(12,:), 'DisplayName','Dormant PAR');
legend();
ylabel({'\bf PAR','\bf \mumol photons m^{-2} s^{-1}'})
%set(gca, 'XTickLabel', []);
text(0.02, 0.9, 'f','Units', 'normalized',  'FontSize', 12);
xlim([2000 2025]);

% Only growing PAR is increasing significantly
[a,~,~,~,stats] = regress(seasonUMBPAR.Dormant,[seasonUMBPAR.Year,ones(size(seasonUMBPAR.Year))]) %p=0.326


hold off;
xlabel('Year','FontWeight','bold');

% save figure
% exportgraphics(gcf, "../figures/main/fig_3.png", 'Resolution', 300)

% %% Figure 4 ----------------------------------------------------------------
% %Species growth and GPP over time
% 
% % read cleaned litter, biomass, and GPP files
% 
% combined_vars = readtable('C:\Users\sarah\Projects\UMBSAnalysis\python_revised_analysis\litter_gpp_biomass_kgC_ha_yr.csv');
% combined_vars = renamevars(combined_vars, "Var1", "year");
% rainbow = [
%      31 120 180   % #1F78B4 acru
%     166 206 227   % #A6CEE3 acsa
%     178 223 138   % #B2DF8A bepa
%     251 154 153   % #FB9A99 fagr
%      51 160  44   % #33A02C pist
%     152  78 163   % #984EA3 pogr
%     196 161 201   % #C4A1C9 potr
%     227  26  28   % #E31A1C quru
% ] / 255;
% 
% figure(4100);
% t=tiledlayout(2,2);
% 
% years = (2000:2021)';
% 
% ax1 = nexttile([1,2]);
% 
% text(0.02, 0.95, 'a', ...
%     'Units', 'normalized', ...
%     'FontSize', 12, ...
%     'HorizontalAlignment', 'left', ...
%     'VerticalAlignment', 'top');
% 
% h = area(ax1, combined_vars.year, ...
%     [combined_vars.biomass_inc_kg_c_ha, combined_vars.litter_kg_c_ha]);
% 
% h(1).FaceColor = '#2f46c4';  % biomass
% h(2).FaceColor = '#93b2db';  % litter 
% xlim([2000, 2021]);
% 
% hold on
% 
% plot(ax1, combined_vars.year,combined_vars.gpp_kgC_ha, '-','DisplayName','GPP', 'Color', '#d61532','LineWidth', 3);
% 
% xlabel('Year')
% ylabel('\bf Annual Change in C (kg C ha^{-1} yr^{-1})')
% 
% legend('Biomass increment', 'Litterfall', 'GPP','Location', 'best', 'Fontsize', 8, 'NumColumns',2)
% ylim([0, 20000])
% xticklabels({})
% xlabel('')
% 
% text(0.02, 0.95, 'a', ...
%     'Units', 'normalized', ...
%     'FontSize', 12, ...
%     'HorizontalAlignment', 'left', ...
%     'VerticalAlignment', 'top');
% 
% figure
% plot(combined_vars.litter_kg_c_ha, combined_vars.biomass_inc_kg_c_ha, '.', 'MarkerSize',20,'Color','#2f46c4')
% [a,~,~,~,stats] = regress(combined_vars.biomass_inc_kg_c_ha,[combined_vars.litter_kg_c_ha,ones(size(combined_vars.litter_kg_c_ha))]) %p=0.326
% synX = (min(combined_vars.litter_kg_c_ha):0.1:max(combined_vars.litter_kg_c_ha))';
% hold on
% plot(synX,[synX ones(size(synX))]*a,'--','Color','#93b2db', 'LineWidth',3);
% text(0.55, 0.95, sprintf('p = %.3f', stats(3)),'Units', 'normalized', 'FontSize',20,  'HorizontalAlignment', 'left','VerticalAlignment', 'top')
% xlabel('\bf Litterfall Carbon', 'FontSize',20)
% ylabel('\bf Biomass Carbon', 'FontSize',20)
% text(0.05, 0.95, 'b', ...
%     'Units', 'normalized', ...
%     'FontSize', 20, ...
%     'HorizontalAlignment', 'left', ...
%     'VerticalAlignment', 'top');
% 
% ax2 = nexttile([1,2]);
% 
% 
% plot(ax2, years,AnnualMeanGrowth.ACRU, '-','DisplayName','ACRU', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.ACRU,[years,ones(size(years))]) %p=0.326
% 
% hold on;
% plot(ax2, years,AnnualMeanGrowth.ACSA, '--','DisplayName','ACSA', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.ACSA,[years,ones(size(years))]) %p=0.326
% 
% plot(ax2, years,AnnualMeanGrowth.BEPA, 'o-','DisplayName','BEPA', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.BEPA,[years,ones(size(years))]) %p=0.326
% 
% plot(ax2, years,AnnualMeanGrowth.PIST, '+-', 'DisplayName','PIST', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.PIST,[years,ones(size(years))]) %p=0.326
% 
% 
% plot(ax2, years,AnnualMeanGrowth.POGR, ':', 'DisplayName','POGR', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.POGR,[years,ones(size(years))]) %p=0.326
% 
% plot(ax2, years,AnnualMeanGrowth.POTR, '^-', 'DisplayName','POTR', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.POTR,[years,ones(size(years))]) %p=0.326
% 
% plot(ax2, years,AnnualMeanGrowth.FAGR, '-.', 'DisplayName','FAGR', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.FAGR,[years,ones(size(years))]) %p=0.326
% 
% plot(ax2, years,AnnualMeanGrowth.QURU, '-*', 'DisplayName','QURU', 'Color', [0 0.5 0],'LineWidth', 1);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.QURU,[years,ones(size(years))]) %p=0.326
% 
% 
% plot(ax2, years,AnnualMeanGrowth.AllSpec, '-k', 'DisplayName','All Species Growth','LineWidth', 4);
% [a,~,~,~,stats] = regress(AnnualMeanGrowth.AllSpec,[years,ones(size(years))]) %p=0.326
% 
% text(0.02, 0.95, 'c', ...
%     'Units', 'normalized', ...
%     'FontSize', 12, ...
%     'HorizontalAlignment', 'left', ...
%     'VerticalAlignment', 'top');
% 
% ylabel('\bf Diameter Growth (cm)');
% xlabel('\bf Year');
% 
% xlim([min(years) max(years)]);
% legend('NumColumns',2,'Fontsize', 8);
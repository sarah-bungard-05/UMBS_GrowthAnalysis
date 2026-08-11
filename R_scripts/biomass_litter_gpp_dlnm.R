# need to redo gpp-biomass/leaf litter analysis with dlnm() package
library(dlnm)
library(splines)
library(patchwork)
library(ggplot2)

setwd('C:/Users/sarah/Projects/UMBSAnalysis/RevisedAnalysis/')

data <- read.csv('litter_gpp_biomass_kgC_ha_yr.csv')
# find int mean,max,min of GPP to define range for dlnm
mean_gpp <- round(mean(data$gpp_kgC_ha))
min_gpp <- round(min(data$gpp_kgC_ha))
max_gpp <- round(max(data$gpp_kgC_ha))

summary(data)

# use crossbasis from dlnm package
cb1.gpp <- crossbasis(data$gpp_kgC_ha, lag=4, argvar=list(fun="ns",df=3),
                     arglag=list(fun="lin"))

# add crossbasis to linear model
stand_mdl <- lm(biomass_inc_kg_c_ha ~ cb1.gpp, data)
leaf_mdl <- lm(litter_kg_c_ha ~ cb1.gpp, data)
sum_mdl <- lm(litter_biomassinc_kgc_ha_yr ~ cb1.gpp, data)

# find predicted effects across lags
stand_pred <- crosspred(cb1.gpp, stand_mdl, at=min_gpp:max_gpp, bylag=1)
leaf_pred <- crosspred(cb1.gpp, leaf_mdl, at=min_gpp:max_gpp, bylag=1)
sum_pred <- crosspred(cb1.gpp, sum_mdl, at=min_gpp:max_gpp, bylag=1)

# plot predictions at mean GPP?

for (lag in seq(0,3)) {
  plot(stand_pred, "slices", lag=lag, col=3, ylab="", 
       ci.arg=list(density=15,lwd=2),main=paste("Stand Biomass, Lag",lag))
  
  plot(leaf_pred, "slices", lag=lag, col=3, ylab="", 
       ci.arg=list(density=15,lwd=2),main=paste("Litter Biomass, Lag",lag))
  
  plot(sum_pred, "slices", lag=lag, col=3, ylab="", 
       ci.arg=list(density=15,lwd=2),main=paste("Total Biomass, Lag",lag))
}

summary(stand_mdl)
summary(leaf_mdl)
summary(sum_mdl)

plot(stand_pred, "lag", ci = "area", col = "blue", 
     ylab = "Effect on Outcome", xlab = "Lag Time")
abline(h = 0, lty = 2, col = "red") # Add a reference line at zero




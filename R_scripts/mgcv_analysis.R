# script to run create GAM by species
library(dplyr)
library(mgcv)
library(gam.hp)
library(broom)
library(gratia)
library(ggplot2)
library(gridExtra)
library(patchwork)
library(grid)
library(scales)
library(gridtext)

# read individual tree growth and biomass data joined with seasonal environmental vars 
all_data <- read.csv('../vars/new_joined_bands.csv')
yr_range = seq(from=2000,to=2021)
all_data <- all_data[all_data$Year %in% yr_range,]

spec_list = c('acsa','acru','bepa','fagr','pist','pogr','potr','quru')

# This loop runs BAM with fREML for all variables at one year and no lag.
# It takes smooths that were significant and creates a GAM that is small enough
# for gam.hp to handle. gam.hp calculated the explained deviance of each
# signficant variable.

# initializing empty dictionaries to save models
mdl = {}
reduced_mdl = {}

# naming the folder that all results will be saved to
run_name = 'GAM_both_lags'
dir.create(paste0(run_name))

form_str <- paste0("annual_growth_calc_cm ~ 
                     s(SWC_DJF_L0, k=var_k, bs='cs') +
                     s(PAR_DJF_L0, k=var_k, bs='cs') +
                     s(VPD_DJF_L0, k=var_k, bs='cs') +
                     s(TA_DJF_L0, k=var_k, bs='cs') +
                     s(SPI_DJF_L0, k=var_k, bs='cs') +
                     
                     s(SWC_MAM_L0, k=var_k, bs='cs') +
                     s(PAR_MAM_L0, k=var_k, bs='cs') +
                     s(VPD_MAM_L0, k=var_k, bs='cs') +
                     s(TA_MAM_L0, k=var_k, bs='cs') +
                     s(SPI_MAM_L0, k=var_k, bs='cs') +
                     
                     s(SWC_JJA_L0, k=var_k, bs='cs') +
                     s(PAR_JJA_L0, k=var_k, bs='cs') +
                     s(VPD_JJA_L0, k=var_k, bs='cs') +
                     s(TA_JJA_L0, k=var_k, bs='cs') +
                     s(SPI_JJA_L0, k=var_k, bs='cs') +
                     
                     s(SWC_SON_L0, k=var_k, bs='cs') +
                     s(PAR_SON_L0, k=var_k, bs='cs') +
                     s(VPD_SON_L0, k=var_k, bs='cs') +
                     s(TA_SON_L0, k=var_k, bs='cs') +
                     s(SPI_SON_L0, k=var_k, bs='cs') +
                     
                     s(SWC_DJF_L1, k=var_k, bs='cs') +
                     s(PAR_DJF_L1, k=var_k, bs='cs') +
                     s(VPD_DJF_L1, k=var_k, bs='cs') +
                     s(TA_DJF_L1, k=var_k, bs='cs') +
                     s(SPI_DJF_L1, k=var_k, bs='cs') +
                     
                     s(SWC_MAM_L1, k=var_k, bs='cs') +
                     s(PAR_MAM_L1, k=var_k, bs='cs') +
                     s(VPD_MAM_L1, k=var_k, bs='cs') +
                     s(TA_MAM_L1, k=var_k, bs='cs') +
                     s(SPI_MAM_L1, k=var_k, bs='cs') +
                     
                     s(SWC_JJA_L1, k=var_k, bs='cs') +
                     s(PAR_JJA_L1, k=var_k, bs='cs') +
                     s(VPD_JJA_L1, k=var_k, bs='cs') +
                     s(TA_JJA_L1, k=var_k, bs='cs') +
                     s(SPI_JJA_L1, k=var_k, bs='cs') +
                     
                     s(SWC_SON_L1, k=var_k, bs='cs') +
                     s(PAR_SON_L1, k=var_k, bs='cs') +
                     s(VPD_SON_L1, k=var_k, bs='cs') +
                     s(TA_SON_L1, k=var_k, bs='cs') +
                     s(SPI_SON_L1, k=var_k, bs='cs')")

# create BAM for each species with formula above
for (spec in spec_list) {
  
  # create a folder for each species
  dir.create(paste0(run_name,"/",spec))
  
  # filter to only rows with that species and plot histogram  of observations
  spec_data <- all_data %>% filter(species_acronym==spec)

  # selecting number of basis functions, sets how wiggly functions will be
  var_k = 3
  
  print(paste("Running BAM for", spec))
  
  # create model
  mdl[[spec]] <- bam(
    as.formula(form_str),
    data = spec_data,
    method = "fREML",
    family = scat(),
    select=TRUE
  )
  
  print("BAM finished, saving results")
  
  # save model summary to csv
  mdl_summary <- tidy(mdl[[spec]])
  write.csv(mdl_summary, file = paste0(run_name, "/",spec,"/",spec,"_all_vars_bm_model_summary.csv"), row.names = FALSE)
  
}

dir.create(paste0(run_name,"/all_spec"))

# run model for all spec
mdl[["all_spec"]] <- bam(
  as.formula(form_str),
  data = all_data,
  method = "fREML",
  family = scat(),
  select=TRUE
)

allspec_mdl_summary <- tidy(mdl[["all_spec"]])
write.csv(allspec_mdl_summary, file = paste0(run_name, "/all_spec/all_spec_all_vars_bm_model_summary.csv"), row.names = FALSE)

sig_allspec_sum <- allspec_mdl_summary[allspec_mdl_summary$p.value<=0.05,]

# fit posthoc GAM for all species

reduced_form = "annual_growth_calc_cm ~"

for (smooth in sig_allspec_sum$term) {
  # remove closing parentheses of smooth name
  st_smooth = substr(smooth, 1, nchar(smooth)-1)

  reduced_form = paste(reduced_form, st_smooth, ", k=var_k, bs='cs') +")
}

# remove last "+" added in loop
reduced_form = substr(reduced_form, 1, nchar(reduced_form)-2)


# create new model
reduced_mdl[["all_spec"]] <- gam(
  as.formula(reduced_form),
  data = all_data,
  method = "REML",
  family = scat(),
  select=TRUE
)

expl_dev <- gam.hp(reduced_mdl[["all_spec"]], type="dev")

sink("../vars/all_spec_gam_hp.txt")
print("--- Summary of gam.hp results on reduced model for all species ---")
expl_dev
sink(file = NULL)

# creating a table with p-values for each smooth for each species + lag
compile_summary <- data.frame(
  term      = character(),
  edf       = numeric(),
  ref.df    = numeric(),
  statistic = numeric(),
  p.value   = numeric(),
  lag       = integer(),
  spec      = character(),
  stringsAsFactors = FALSE
)

plot_spec = c('acsa','acru','bepa','fagr','pist','pogr','potr','quru', 'all_spec')

for (spec in plot_spec) {
  out_dir = paste0(run_name,"/",spec,"/")
  read_mdl_summary <- read.csv(paste0(out_dir,spec,'_all_vars_bm_model_summary.csv'))
  read_mdl_summary$spec <- spec
  compile_summary <- bind_rows(compile_summary, read_mdl_summary)
}


compile_summary$lag <-  stringr::str_sub(compile_summary$term, -2, -2)
compile_summary$lag <- as.integer(compile_summary$lag)

# filter compile_summary for significant smooths
compile_summary <- compile_summary[compile_summary$p.value<=0.05,]

# write.csv(compile_summary, file="sig_GAM_reduced_summary_all_spec_lag.csv")
# all_summary <- read.csv('GAM_summary_all_spec_lag.csv')

# now I would like to make one plot per predictor with all significant smooths
# for each species and season


# getting variance from post hoc tests with glm
# recreating each smooth with ns(df=rounded edf)
lags = c(1,0)
vars = c("SWC","PAR","TA","SPI","VPD")
seas_list = c("DJF","MAM","JJA","SON")
spec_list = c('acsa','acru','bepa','fagr','pist','pogr','potr','quru')



R2_mdl = {}

annual_avg_growth <- read.csv('../vars/detrended_mean_env_vars_growth.csv') # or detrended_mean_growth_predictors.csv

compile_summary$posthoc_R2 = NA
posthoc_plot_list = list()

for (var in vars) {
  for (lag in lags) {
    for (seas in seas_list){
      
      mean_pred <- paste0(var,'_',seas,'_L',lag)
      
      predictor <- paste0(var,'_',seas,'_L',lag)
      smooth <- paste0('s(',predictor,')')
      
      sig_spec <- unique(compile_summary$spec[compile_summary$term == smooth])
      
      p <- ggplot()
      
      if (length(sig_spec) > 0) {
        
        for (spec in sig_spec) {
          
          # find information about GAM results of this term in compile_summary
          term_mask <- compile_summary$term == paste0('s(',predictor,')')
          spec_mask <- compile_summary$spec ==spec
          
          if (spec!="all_spec") {
            
            gam_df <- round(compile_summary$edf[term_mask & spec_mask])
            
            R2_formula <- as.formula(
              paste0(toupper(spec)," ~ splines::ns(", mean_pred, ", df = ", gam_df, ")")
            )
            
            R2_mdl <- lm(R2_formula, data = annual_avg_growth)
            
            compile_summary$posthoc_R2[term_mask&spec_mask] <- summary(R2_mdl)$adj.r.squared
            
            plot_formula <- as.formula(
              paste0("y ~ splines::ns(x, df = ", gam_df, ")")
            ) 
            
          } else if (spec=="all_spec"){
            
            gam_df <- round(compile_summary$edf[term_mask & spec_mask])
            
            R2_formula <- as.formula(
              paste0("AllSpec ~ splines::ns(", mean_pred, ", df = ", gam_df, ")")
            )
            
            R2_mdl <- lm(R2_formula, data = annual_avg_growth)
            
            compile_summary$posthoc_R2[term_mask&spec_mask] <- summary(R2_mdl)$adj.r.squared
            
            # plot_formula <- as.formula(
            #   paste0("y ~ splines::ns(x, df = ", gam_df, ")")
            # ) 
            #   
            }
          
          # offset = match(spec, sig_spec) * 0.13
          # p <- p + 
          #   # geom_smooth(data = annual_avg_growth,
          #   #             aes(x=.data[[mean_pred]], y=.data[[toupper(spec)]]),
          #   #                 method = "lm", formula = plot_formula, se=TRUE,
          #   #             color=species_cols[spec]) +
          #   geom_point(data = annual_avg_growth,
          #              aes(x=.data[[mean_pred]], y=.data[[toupper(spec)]]),
          #              color=species_cols[spec], alpha = 0.6) +
          #   theme_minimal() +
          #   annotate("label",
          #            x = I(0.85), y = I(1-offset),
          #            label = paste0('',round(summary(R2_mdl)$adj.r.squared, digits=2)),
          #            color=species_cols[spec],
          #            size=2) +
          #   theme(
          #     axis.title.y = element_blank(),
          #     axis.title.x = element_blank())
          
        }
      }
      # posthoc_plot_list[[length(posthoc_plot_list) + 1]] <- p
    }
  }
}

# filtering R2 so I can see
large_r2_compile_summary = compile_summary[compile_summary$posthoc_R2>=0.10,]

# FINAL FIGURE
species_cols <- c(
  "potr" = "#C6A7CF",  # light lavender
  "pogr" = "#984EA3",  # purple
  "pist" = "#33A02C",  # green
  "bepa" = "#B2D97A",  # light green
  "acsa" = "#A6CEE3",  # light blue
  "acru" = "#2C7BB6",  # blue
  "fagr" = "#FB9A99",  # pink
  "quru" = "#E31A1C",   # red
  "all_spec" = "#000000" 
)

lags = c(1,0)
vars = c("SWC","PAR","TA","SPI","VPD")
seas_list = c("DJF","MAM","JJA","SON")
n_steps = 100

plot_list = list()

for (var in vars) {
  for (seas in seas_list){
    #initialize plot
    line_present = 0
    p <- ggplot()
    r_offset = 0
    for (lag in lags) {
      
      term = paste0('s(',var,'_',seas,'_L',lag,')')

      # remove s( )
      st_smooth <- substr(term, 3, nchar(term)-1)      
      
      # find all the species that had this significant smooth
      sig_spec <- unique(compile_summary$spec[compile_summary$term == term])
      
      if (length(sig_spec)>0) {
        line_present=1
        # find range from min to max of the variable
        var_min <- min(all_data[[st_smooth]], na.rm = TRUE)
        var_max <- max(all_data[[st_smooth]], na.rm = TRUE)
        inc <- (var_max-var_min)/n_steps
        
        var_x <- seq(from=var_min,to=var_max,by=inc)      
        
        for (spec in sig_spec) {
          
          # # find mean values of all other variable in order to hold constant and see
          # # partial effect
          #  vars <- attr(reduced_mdl[[spec]]$terms, "term.labels")
          #  other_vars <- setdiff(vars, term)
          #  other_vars <- substr(other_vars, 3, nchar(other_vars)-1)
          #  
          
          sm <- smooth_estimates(mdl[[spec]], select = term)

          
          if (lag==0){
            lt = "solid"
          }
          else if (lag==1) {
            lt='dashed'
          }
          
          p <- p + 
            geom_ribbon(
              data = sm,
              aes(x=.data[[st_smooth]],
                  ymin = .estimate - .se, 
                  ymax = .estimate + .se), 
              fill = species_cols[spec],
              alpha = 0.3) +
            
            geom_line(
              data = sm,
              aes(x=.data[[st_smooth]], y = .estimate),
              color=species_cols[spec],
              linewidth = 1, linetype = lt) +
            
            scale_y_continuous(labels = label_number(accuracy = 0.01)) +
            
            theme(
              axis.title.y = element_blank(),
              axis.title.x = element_blank()
              
            )
          
          if (term %in%large_r2_compile_summary$term) {
            row_mask = large_r2_compile_summary$term == term
            if (any(large_r2_compile_summary$spec[row_mask]==spec)) {
              spec_mask = large_r2_compile_summary$spec == spec
              r_sq = large_r2_compile_summary$posthoc_R2[row_mask&spec_mask]
              current_lag <- large_r2_compile_summary$lag[row_mask&spec_mask]
              if (current_lag == 1) {
                p <- p + annotate("label", x = Inf, y = Inf, hjust = 0.1, vjust = 0.9+r_offset, label = paste0("italic(R)^2 == ", round(r_sq, 2), " ~ '*'"), size = 3, color = species_cols[spec], parse = TRUE)
                
              } else {
                p <- p + annotate("label", x = Inf, y = Inf, hjust = 0.1, vjust = 0.9+r_offset, label = paste0("italic(R)^2 == ", round(r_sq, 2)), size = 3, color = species_cols[spec], parse = TRUE)
              }
              r_offset = r_offset + 1
              
            }
          }
          
          # print(paste('NAs for',spec,var,seas,lag,':',sum(is.na(sm[[st_smooth]]) & is.na(sm['.estimate']))))
          
          # if (!all((lag == 1) & (seas == "DJF"))) {
          #   p <- p + theme(
          #     axis.title.y = element_blank(),
          #     axis.text.y = element_blank(),
          #     axis.ticks.y = element_blank()
          #   )
          # }

          # p <- p + coord_cartesian(ylim = c(-0.2, 0.2))
        }
      }
    }
    if (line_present==0){
        p <- plot_spacer()
    }
    plot_list[[length(plot_list) + 1]] <- p + coord_cartesian(clip = "off") +
      theme(plot.margin = margin(5.5, 35, 5.5, 5.5))
  }
}

row_lbl = {}
col_lbl = {}

for (i in seq(1,length(vars))) {
  row_lbl[[i]] <- free(wrap_elements(panel = textGrob(vars[i], rot = 90, gp = gpar(fontface = "bold", fontsize = 14))))
}

col_lbl[[5]] <- wrap_elements(panel = textGrob("", rot = 0, gp = gpar(fontface = "bold", fontsize = 14)))
for (i in seq(1,length(seas_list))) {

  col_lbl[[i]] <- wrap_elements(panel = textGrob(seas_list[i], rot = 0, gp = gpar(fontface = "bold", fontsize = 14)))
  
}

y_label <- free(wrap_elements(panel = textGrob("Partial Effect of Predictor", rot = 90, gp = gpar(fontsize = 14))))
x_label <- free(wrap_elements(panel = textGrob("Season", rot = 0, gp = gpar(fontsize = 14))))

r4_w <- 0.3
r1 <- (row_lbl[[1]] | plot_list[1] | plot_list[2] |plot_list[3] |plot_list[4]) + plot_layout(widths = c(0.05, 0.2375, 0.2375, 0.2375, 0.2375))
r2 <- (row_lbl[[2]] | plot_list[5] | plot_list[6] |plot_list[7] |plot_list[8]) + plot_layout(widths = c(0.05, 0.2375, 0.2375, 0.2375, 0.2375))
r3 <- (row_lbl[[3]] | plot_list[9] | plot_list[10] |plot_list[11] |plot_list[12]) + plot_layout(widths = c(0.05, 0.2375, 0.2375, 0.2375, 0.2375))
r4 <- (row_lbl[[4]] | plot_list[13] | plot_list[14] |plot_list[15] |plot_list[16]) + plot_layout(widths = c(0.05, 0.2375, 0.2375, 0.2375, 0.2375))
r5 <- (row_lbl[[5]] | plot_list[17] | plot_list[18] |plot_list[19] |plot_list[20]) + plot_layout(widths = c(0.05,r4_w,  0.2375, 0.2375, 0.2375))

col_lbls <- (plot_spacer() | col_lbl[[1]] | col_lbl[[2]] | col_lbl[[3]] | col_lbl[[4]]) + plot_layout(widths = c(0.05, 0.2375, 0.2375, 0.2375, 0.2375))

final_plt <- (r1 / r2 / r3 / r4 / r5 / col_lbls) + plot_layout(heights=c(1,1,1,1,1,0.2))

# 
# 
# # 1. Create a plot
# plot(1:18, 1:18, c("#C6A7CF","#984EA3","#33A02C","#B2D97A", "#A6CEE3","#2C7BB6", "#FB9A99","#E31A1C","#000000"), pch = 16)
# 
# # 2. Add the legend
# legend(
#   "topleft",                             # Placement position keyword
#   legend = c("POTR","POGR", "PIST", "BEPA", "ACSA", "ACRU" , "FAGR", "QURU", "All species"),   # Display text for entries
#   col = c("#C6A7CF","#984EA3","#33A02C","#B2D97A", "#A6CEE3","#2C7BB6", "#FB9A99","#E31A1C","#000000"),       # Matching line/point colors
#   title = "Species"             # Title of the legend
# )     

# saving
ggsave(
  filename = "../figures/main/fig_6.png",
  plot = final_plt,
  width = 12,         # Standard single-column journal width
  height = 9,      # Matches a standard 4:3 aspect ratio
  units = "in",      # Can also use "cm" or "mm"
  dpi = 300          # Minimum publication standard (use "print" or 300/600)
)

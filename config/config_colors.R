# config_colors.R
# purpose: set global color palettes and colors for all workflows

suppressPackageStartupMessages({
  library(RColorBrewer)
})


#----global color palette----


# Set2 palette (8 colors)
set2 <- brewer.pal(8, "Set2")
#c("#66C2A5FF", "#FC8D62FF", "#8DA0CBFF", "#E78AC3FF", "#A6D854FF", "#FFD92FFF", "#E5C494FF", "#B3B3B3FF")

 workflow_colors <- function(groups) {
  groups <- factor(groups)
  n_groups <- length(levels(groups))
  
  # handle color dynamically up to n of groups
  if (n_groups == 1) {
    pal <- set2[1]
  } else if (n_groups == 2) {
    pal <- set2[1:2]
  } else if (n_groups <= 8) {
    pal <- set2[1:n_groups]
  } else {
    pal <- colorRampPalette(set2)(n_groups)
  }
  return(pal[as.numeric(groups)])
  }

#----fixed color setting----
 # neutral color for reference, backgroupd, midpoint, other
 ref_col <- set2[8] 
 

 
 
